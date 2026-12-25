#if Sample
    public import Random

    extension Random {

        @frozen
        public enum Arrangement: Hashable {

            case unspecified

            case preserved
        }
    }
#endif
