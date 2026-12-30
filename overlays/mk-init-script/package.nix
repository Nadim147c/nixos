{
  lib,
  stdenv,
  ripgrep,
  sd,
  writableTmpDirAsHomeHook,

  extension,
  targetShell,
  initScript,
  userDirs,
  name,
}:
stdenv.mkDerivation {
  name = "init-${name}.${extension}";

  src = initScript;
  dontUnpack = true;

  nativeBuildInputs = [
    sd
    ripgrep
    writableTmpDirAsHomeHook
  ];

  buildPhase = ''
    runHook preBuild
    ${lib.getExe targetShell} -c "$src" > $out
    runHook postBuild
  '';

  fixupPhase = ''
    runHook preFixup

    substituteInPlace $out \
      --replace-quiet "$HOME/.config" "${userDirs.config}" \
      --replace-quiet "$HOME/.cache" "${userDirs.cache}" \
      --replace-quiet "$HOME/.local/share" "${userDirs.data}" \
      --replace-quiet "$HOME/.local/state" "${userDirs.state}" \
      --replace-quiet "$HOME" "${userDirs.home}"

    runHook postFixup
  '';

  installCheckPhase = ''
    runHook preInstallCheck
    [ ! -s "$out" ]
    runHook postInstallCheck
  '';
}
