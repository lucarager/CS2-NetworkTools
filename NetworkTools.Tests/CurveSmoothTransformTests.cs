namespace NetworkTools.Tests {
    using Colossal.Mathematics;

    using NetworkTools.Systems.Tools.RoadShape;

    using NUnit.Framework;

    using Unity.Mathematics;

    [TestFixture]
    public class CurveSmoothTransformTests {
        [Test]
        public void FullStrengthSmoothsAJoinWithAReversedEdge() {
            var first = Edge(new float3(0f, 1f, 0f), new float3(30f, 4f, 0f), 0.05f, 0.45f);
            var last = Edge(first.Bezier.d, new float3(30f, 7f, 30f), 0.45f, 0.95f, forward: false);
            var originalFirst = first.Bezier;
            var originalLast = last.Bezier;
            var transform = new CurveSmoothTransform(first, last, 75f, 1f);

            transform.Process(ref first, 0, default, default);
            transform.Process(ref last, 1, default, default);

            Assert.That(first.Bezier.a, Is.EqualTo(originalFirst.a));
            Assert.That(last.Bezier.a, Is.EqualTo(originalLast.a));
            Assert.That(math.distance(first.Bezier.d.xz, last.Bezier.d.xz), Is.LessThan(0.001f));
            Assert.That(math.distance(first.Bezier.d.xz, originalFirst.d.xz), Is.GreaterThan(1f));
            var incoming = math.normalize((first.Bezier.d - first.Bezier.c).xz);
            var outgoing = math.normalize((last.Bezier.c - last.Bezier.d).xz);
            Assert.That(math.dot(incoming, outgoing), Is.GreaterThan(0.999f));
            Assert.That(Heights(first.Bezier), Is.EqualTo(Heights(originalFirst)));
            Assert.That(Heights(last.Bezier), Is.EqualTo(Heights(originalLast)));
        }

        [TestCase(0f)]
        [TestCase(0.5f)]
        public void StrengthBlendsFromTheOriginalCurve(float strength) {
            var first = Edge(new float3(0f, 0f, 0f), new float3(30f, 0f, 0f), 0f, 0.5f);
            var last = Edge(first.Bezier.d, new float3(30f, 0f, 30f), 0.5f, 1f);
            var fullStrength = new CurveSmoothTransform(first, last, 60f, 1f);
            var blended = new CurveSmoothTransform(first, last, 60f, strength);
            var original = first;

            fullStrength.Process(ref first, 0, default, default);
            var expected = math.lerp(original.Bezier.d, first.Bezier.d, strength);
            blended.Process(ref original, 0, default, default);

            Assert.That(math.distance(original.Bezier.d, expected), Is.LessThan(0.001f));
        }

        private static EdgeState Edge(float3 start, float3 end, float startRatio, float endRatio, bool forward = true) {
            var curve = new Bezier4x3(start, math.lerp(start, end, 1f / 3f), math.lerp(start, end, 2f / 3f), end);
            return new EdgeState {
                Bezier = forward ? curve : MathUtils.Invert(curve),
                IsForward = forward,
                StartPointAbsoluteRatio = startRatio,
                EndPointAbsoluteRatio = endRatio,
            };
        }

        private static float4 Heights(Bezier4x3 curve) => new float4(curve.a.y, curve.b.y, curve.c.y, curve.d.y);
    }
}
