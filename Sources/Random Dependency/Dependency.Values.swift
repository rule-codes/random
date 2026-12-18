#if Dependency
    public import Dependency
    public import Random

    extension Dependency.Values {

        public var random: Random.Shared {
            get { self[Random.Key.self] }
            set { self[Random.Key.self] = newValue }
        }
    }
#endif
