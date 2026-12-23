#if Sample
    public import Random

    extension Random {

        @frozen
        public enum Arrangement: Hashable, Sendable {

            case unspecified

            case preserved
        }
    }
#endif
