namespace NetworkTools.Systems.Tools.RoadShape {
    using Colossal.Mathematics;

    using Unity.Collections;
    using Unity.Mathematics;

    /// <summary>
    /// Smooths curves by fitting edges to a smooth Bezier curve.
    /// </summary>
    public struct CurveSmoothTransform : IPathTransformation {
        private Bezier4x3 m_ReferenceCurve;
        private float m_StartRatio;
        private float m_RatioSpan;
        private float m_Strength;

        public void PreProcess(ref NativeArray<EdgeState> edges, in ShapeTransformContext ctx, in ShapeJobConfig config) {
            if (edges.Length == 0) {
                m_Strength = 0f;
                return;
            }

            this = new CurveSmoothTransform(edges[0], edges[edges.Length - 1], ctx.TotalLength, config.SmoothingFactor);
        }

        internal CurveSmoothTransform(EdgeState firstEdge, EdgeState lastEdge, float totalLength, float strength) : this() {
            m_Strength = math.saturate(strength);
            if (m_Strength == 0f) {
                return;
            }

            var first = firstEdge.IsForward ? firstEdge.Bezier : MathUtils.Invert(firstEdge.Bezier);
            var last = lastEdge.IsForward ? lastEdge.Bezier : MathUtils.Invert(lastEdge.Bezier);
            m_StartRatio = firstEdge.StartPointAbsoluteRatio;
            m_RatioSpan = lastEdge.EndPointAbsoluteRatio - m_StartRatio;

            var chord = last.d.xz - first.a.xz;
            var chordLength = math.length(chord);
            if (m_RatioSpan <= 0f || chordLength < 0.01f) {
                m_Strength = 0f;
                return;
            }

            var length = totalLength * m_RatioSpan;
            var handleLength = math.min(length, 2f * chordLength) / 3f;
            var chordDirection = chord / chordLength;
            var startDirection = math.normalizesafe((first.b - first.a).xz, chordDirection);
            var endDirection = math.normalizesafe((last.d - last.c).xz, chordDirection);
            var startControl = first.a;
            var endControl = last.d;
            startControl.xz += startDirection * handleLength;
            endControl.xz -= endDirection * handleLength;
            m_ReferenceCurve = new Bezier4x3(first.a, startControl, endControl, last.d);
        }

        public void Process(ref EdgeState edge, int index, in ShapeTransformContext ctx, in ShapeJobConfig config) {
            if (m_Strength == 0f) {
                return;
            }

            var start = math.saturate((edge.StartPointAbsoluteRatio - m_StartRatio) / m_RatioSpan);
            var end = math.saturate((edge.EndPointAbsoluteRatio - m_StartRatio) / m_RatioSpan);
            if (end <= start) {
                return;
            }

            var target = MathUtils.Cut(m_ReferenceCurve, new Bounds1(start, end));
            if (!edge.IsForward) {
                target = MathUtils.Invert(target);
            }

            var curve = edge.Bezier;
            curve.a.xz = math.lerp(curve.a.xz, target.a.xz, m_Strength);
            curve.b.xz = math.lerp(curve.b.xz, target.b.xz, m_Strength);
            curve.c.xz = math.lerp(curve.c.xz, target.c.xz, m_Strength);
            curve.d.xz = math.lerp(curve.d.xz, target.d.xz, m_Strength);
            edge.Bezier = curve;
        }

        public void PostProcess(ref NativeArray<EdgeState> edges, in ShapeTransformContext ctx, in ShapeJobConfig config) {
        }
    }
}
