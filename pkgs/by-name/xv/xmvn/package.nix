{
  lib,
  coreutils,
  jre,
  libarchive,
  makeWrapper,
  fetchFromGitHub,
  maven,
  nix-update-script,
}:

maven.buildMavenPackage (finalAttrs: {
  pname = "xmvn";
  version = "5.1.0";
  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    libarchive
    makeWrapper
  ];

  src = fetchFromGitHub {
    owner = "fedora-java";
    repo = "xmvn";
    tag = finalAttrs.version;
    hash = "sha256-HEt13/2r4Kg1Dty72UfsxlGkqYI4ye/wNUilLfRS9hI=";
  };

  mvnHash = "sha256-fLYTVkHjrIGFTaCgdzpIcpEN5vUDL7OzJhAOxwVgnrs=";

  doCheck = false;

  installPhase = ''
    mkdir $out

    FILES=(target/xmvn-*-bin.tar.gz)
    bsdtar --extract --file ''${FILES[0]} --strip-components 1 --directory $out

    wrapProgram $out/bin/* \
      --prefix PATH : ${
        lib.makeBinPath [
          coreutils
          jre
        ]
      } \
      --set JAVA_HOME ${jre}

      ls -lah $out
    wrapProgram $out/bin/sonar-scanner-debug \
      --prefix PATH : ${lib.makeBinPath [ coreutils ]}
  '';

  #  mvnParameters = "-Dproject.build.outputTimestamp=1980-01-01T00:00:02Z";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "XMvn is a set of free software components that are useful in packaging Java software which build is managed by Apache Maven";
    homepage = "https://github.com/fedora-java/xmvn";
    changelog = "https://github.com/fedora-java/xmvn/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ ];
    mainProgram = "xmvn";
    platforms = lib.platforms.all;
  };
})
