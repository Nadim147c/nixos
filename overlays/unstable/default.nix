inputs: _final: prev: {
  unstable = import inputs.unstable {
    inherit (prev.stdenv.hostPlatform) system;
    inherit (prev) config;
  };
}
