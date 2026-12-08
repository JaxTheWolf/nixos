(final: prev: {
  ddcutil = prev.ddcutil.overrideAttrs (old: rec {
    version = "2.2.7";
    src = prev.fetchFromGitHub {
      owner = "rockowitz";
      repo = "ddcutil";
      rev = "v${version}";
      hash = "sha256-+cTkix6WfwlwKvkciwkFkID7wWhMellF1lBbWxVXvcE=";
    };
  });
})
