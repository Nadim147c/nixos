{ lib, ... }:
let
  assign = map (name: {
    inherit name;
  });
  assignScore =
    score:
    map (name: {
      inherit name score;
    });

  # MB per minute, ported from sonarr.py / radarr.py
  sizes =
    min: preferred: max:
    map (name: {
      inherit
        name
        min
        preferred
        max
        ;
    });

  qualitySizes =
    remux:
    sizes 15 40 50 [
      "HDTV-720p"
      "WEBDL-720p"
      "WEBRip-720p"
      "Bluray-720p"
    ]
    ++ sizes 24 64 80 [
      "HDTV-1080p"
      "WEBDL-1080p"
      "WEBRip-1080p"
      "Bluray-1080p"
      remux
    ];
in
{
  flake.tree.nixos.server.recyclarr =
    { config, pkgs, ... }:
    {
      systemd.services.recyclarr = {
        # sync on boot as well as on the daily timer
        wantedBy = lib.singleton "multi-user.target";
        wants = lib.singleton "arr-setup.service";
        after = lib.singleton "arr-setup.service";
        preStart = lib.mkAfter ''
          : "''${SONARR__AUTH__APIKEY:?}" "''${RADARR__AUTH__APIKEY:?}"
          ${lib.getExe pkgs.jq} \
            '.sonarr.sonarr.api_key = $ENV.SONARR__AUTH__APIKEY | .radarr.radarr.api_key = $ENV.RADARR__AUTH__APIKEY' \
            /var/lib/recyclarr/config.yml > /var/lib/recyclarr/config.yml.tmp
          mv /var/lib/recyclarr/config.yml.tmp /var/lib/recyclarr/config.yml
        '';
        serviceConfig = {
          EnvironmentFile = config.sops.secrets.arr.path;
          UMask = "0077";
          Restart = "on-failure";
          RestartSec = 60;
        };
      };

      services.recyclarr = {
        enable = true;
        configuration = {
          sonarr.sonarr = {
            base_url = "http://127.0.0.1:${toString config.services.sonarr.settings.server.port}";
            # populated in preStart from sops.secrets.arr
            api_key = "";
            media_naming = {
              series = "jellyfin-tvdb";
              season = "default";
              episodes = {
                rename = true;
                standard = "default";
                daily = "default";
                anime = "default";
              };
            };
            quality_definition = {
              type = "series";
              qualities = qualitySizes "Bluray-1080p Remux";
            };
            custom_formats = [
              {
                trash_ids = [
                  "949c16fe0a8147f50ba82cc2df9411c9" # Anime BD Tier 01 (Top SeaDex Muxers)
                  "ed7f1e315e000aef424a58517fa48727" # Anime BD Tier 02 (SeaDex Muxers)
                  "096e406c92baa713da4a72d88030b815" # Anime BD Tier 03 (SeaDex Muxers)
                  "30feba9da3030c5ed1e0f7d610bcadc4" # Anime BD Tier 04 (SeaDex Muxers)
                  "545a76b14ddc349b8b185a6344e28b04" # Anime BD Tier 05 (Remuxes)
                  "25d2afecab632b1582eaf03b63055f72" # Anime BD Tier 06 (FanSubs)
                  "0329044e3d9137b08502a9f84a7e58db" # Anime BD Tier 07 (P2P/Scene)
                  "c81bbfb47fed3d5a3ad027d077f889de" # Anime BD Tier 08 (Mini Encodes)
                  "e0014372773c8f0e1bef8824f00c7dc4" # Anime Web Tier 01 (Muxers)
                  "19180499de5ef2b84b6ec59aae444696" # Anime Web Tier 02 (Top FanSubs)
                  "c27f2ae6a4e82373b0f1da094e2489ad" # Anime Web Tier 03 (Official Subs)
                  "4fd5528a3a8024e6b49f9c67053ea5f3" # Anime Web Tier 04 (Official Subs)
                  "29c2a13d091144f63307e4a8ce963a39" # Anime Web Tier 05 (FanSubs)
                  "dc262f88d74c651b12e9d90b39f6c753" # Anime Web Tier 06 (FanSubs)
                  "b4a1b3d705159cdca36d71e57ca86871" # Anime Raws
                  "9c14d194486c4014d422adc64092d794" # Dubs Only
                  "d2d7b8a9d39413da5f44054080e028a3" # v0
                  "273bd326df95955e1b6c26527d1df89b" # v1
                  "228b8ee9aa0a609463efca874524a6b8" # v2
                  "0e5833d3af2cc5fa96a0c29cd4477feb" # v3
                  "4fc15eeb8f2f9a749f918217d4234ad8" # v4
                  "15a05bc7c1a36e2b57fd628f8977e2fc" # AV1
                  "07a32f77690263bb9fda1842db7e273f" # VOSTFR
                  "b2550eb333d27b75833e25b8c2557b38" # 10bit
                  "026d5aadd1a6b4e550b134cb6c72b3ca" # Uncensored
                  "9965a052eb87b0d10313b1cea89eb451" # Remux Tier 01
                  "8a1d0c3d7497e741736761a1da866a2e" # Remux Tier 02
                  "e6258996055b9fbab7e9cb2f75819294" # WEB Tier 01
                  "58790d4e2fdcd9733aa7ae68ba2bb503" # WEB Tier 02
                  "d84935abd3f8556dcd51d4f27e22d0a6" # WEB Tier 03
                ];
                assign_scores_to = assign [
                  "Anime - Dual Audio"
                  "Anime - Original Audio"
                ];
              }
              {
                trash_ids = [
                  "d7c747094a7c65f4c2de083c24899e8b" # FreeLeach
                ];
                assign_scores_to = assignScore 1000 [
                  "Anime - Dual Audio"
                  "Anime - Original Audio"
                ];
              }
              {
                trash_ids = [
                  "418f50b10f1907201b6cfdf881f467b7" # Anime Dual Audio
                ];
                assign_scores_to = assignScore 5000 [ "Anime - Dual Audio" ];
              }
              {
                trash_ids = [
                  "e3515e519f3b1360cbfc17651944354c" # Anime LQ Groups
                ];
                assign_scores_to = assignScore 0 [
                  "Anime - Dual Audio"
                  "Anime - Original Audio"
                ];
              }
              {
                trash_ids = [
                  "85c61753df5da1fb2aab6f2a47426b09" # BR-DISK
                  "e2315f990da2e2cbfc9fa5b7a6fcfe48" # LQ (Release Title)
                  "47435ece6b99a0b477caf360e79ba0bb" # x265 (HD)
                  "fbcb31d8dabd2a319072b84fc0b7249c" # Extras
                  "15a05bc7c1a36e2b57fd628f8977e2fc" # AV1
                  "ec8fa7296b64e8cd390a1600981f3923" # Repack/Proper
                  "eb3d5cc0a2be0db205fb823640db6a3c" # Repack v2
                  "44e7c4de10ae50265753082e5dc76047" # Repack v3
                  "d660701077794679fd59e8bdf4ce3a29" # AMZN
                  "f67c9ca88f463a48346062e8ad07713f" # ATVP
                  "77a7b25585c18af08f60b1547bb9b4fb" # CC
                  "36b72f59f4ea20aad9316f475f2d9fbb" # DCU
                  "dc5f2bb0e0262155b5fedd0f6c5d2b55" # DSCP
                  "89358767a60cc28783cdc3d0be9388a4" # DSNP
                  "7a235133c87f7da4c8cccceca7e3c7a6" # HBO
                  "a880d6abc21e7c16884f3ae393f84179" # HMAX
                  "f6cce30f1733d5c8194222a7507909bb" # Hulu
                  "0ac24a2a68a9700bcb7eeca8e5cd644c" # iT
                  "81d1fbf600e2540cee87f3a23f9d3c1c" # MAX
                  "d34870697c9db575f17700212167be23" # NF
                  "1656adc6d7bb2c8cca6acfb6592db421" # PCOK
                  "c67a75ae4a1715f2bb4d492755ba4195" # PMTP
                  "ae58039e1319178e6be73caab5c42166" # SHO
                  "1efe8da11bfd74fbbcd4d8117ddb9213" # STAN
                  "9623c5c9cac8e939c1b9aedd32f640bf" # SYFY
                  "9965a052eb87b0d10313b1cea89eb451" # Remux Tier 01
                  "8a1d0c3d7497e741736761a1da866a2e" # Remux Tier 02
                  "d6819cba26b1a6508138d25fb5e32293" # Blu-ray Tier 01
                  "c2216b7b8aa545dc1ce8388c618f8d57" # Blu-ray Tier 02
                  "e6258996055b9fbab7e9cb2f75819294" # WEB Tier 01
                  "58790d4e2fdcd9733aa7ae68ba2bb503" # WEB Tier 02
                  "d84935abd3f8556dcd51d4f27e22d0a6" # WEB Tier 03
                  "d0c516558625b04b363fa6c5c2c7cfd4" # WEB Scene
                ];
                assign_scores_to = assign [ "HD - 1080p" ];
              }
              {
                trash_ids = [
                  "d7c747094a7c65f4c2de083c24899e8b" # FreeLeach
                ];
                assign_scores_to = assignScore 1000 [ "HD - 1080p" ];
              }
            ];
            quality_profiles = [
              {
                name = "Anime - Dual Audio";
                reset_unmatched_scores = {
                  enabled = true;
                };
                upgrade = {
                  allowed = false;
                  until_quality = "Bluray-1080p";
                };
                min_format_score = 5000;
                score_set = "anime-sonarr";
                quality_sort = "top";
                qualities = [
                  {
                    name = "Bluray-1080p";
                    qualities = [
                      "Bluray-1080p Remux"
                      "Bluray-1080p"
                    ];
                  }
                  {
                    name = "WEB 1080p";
                    qualities = [
                      "WEBDL-1080p"
                      "WEBRip-1080p"
                      "HDTV-1080p"
                    ];
                  }
                  {
                    name = "Bluray-720p";
                  }
                  {
                    name = "WEB 720p";
                    qualities = [
                      "WEBDL-720p"
                      "WEBRip-720p"
                      "HDTV-720p"
                    ];
                  }
                  {
                    name = "Bluray-480p";
                  }
                  {
                    name = "WEB 480p";
                    qualities = [
                      "WEBDL-480p"
                      "WEBRip-480p"
                    ];
                  }
                  {
                    name = "DVD";
                  }
                  {
                    name = "SDTV";
                  }
                ];
              }
              {
                name = "Anime - Original Audio";
                reset_unmatched_scores = {
                  enabled = true;
                };
                upgrade = {
                  allowed = false;
                  until_quality = "Bluray-1080p";
                };
                min_format_score = 100;
                score_set = "anime-sonarr";
                quality_sort = "top";
                qualities = [
                  {
                    name = "Bluray-1080p";
                    qualities = [
                      "Bluray-1080p Remux"
                      "Bluray-1080p"
                    ];
                  }
                  {
                    name = "WEB 1080p";
                    qualities = [
                      "WEBDL-1080p"
                      "WEBRip-1080p"
                      "HDTV-1080p"
                    ];
                  }
                  {
                    name = "Bluray-720p";
                  }
                  {
                    name = "WEB 720p";
                    qualities = [
                      "WEBDL-720p"
                      "WEBRip-720p"
                      "HDTV-720p"
                    ];
                  }
                  {
                    name = "Bluray-480p";
                  }
                  {
                    name = "WEB 480p";
                    qualities = [
                      "WEBDL-480p"
                      "WEBRip-480p"
                    ];
                  }
                  {
                    name = "DVD";
                  }
                  {
                    name = "SDTV";
                  }
                ];
              }
              {
                name = "HD - 1080p";
                reset_unmatched_scores = {
                  enabled = true;
                };
                upgrade = {
                  allowed = false;
                  until_quality = "Bluray-1080p";
                };
                min_format_score = 0;
                qualities = [
                  {
                    name = "Bluray-1080p";
                    qualities = [
                      "Bluray-1080p Remux"
                      "Bluray-1080p"
                    ];
                  }
                  {
                    name = "WEB 1080p";
                    qualities = [
                      "WEBDL-1080p"
                      "WEBRip-1080p"
                      "HDTV-1080p"
                    ];
                  }
                  {
                    name = "Bluray-720p";
                  }
                  {
                    name = "WEB 720p";
                    qualities = [
                      "WEBDL-720p"
                      "WEBRip-720p"
                      "HDTV-720p"
                    ];
                  }
                  {
                    name = "Bluray-480p";
                  }
                  {
                    name = "WEB 480p";
                    qualities = [
                      "WEBDL-480p"
                      "WEBRip-480p"
                    ];
                  }
                  {
                    name = "DVD";
                  }
                  {
                    name = "SDTV";
                  }
                ];
                quality_sort = "top";
              }
            ];
          };
          radarr.radarr = {
            base_url = "http://127.0.0.1:${toString config.services.radarr.settings.server.port}";
            # populated in preStart from sops.secrets.arr
            api_key = "";
            media_naming = {
              folder = "jellyfin-tmdb";
              movie = {
                rename = true;
                standard = "jellyfin-tmdb";
              };
            };
            quality_definition = {
              type = "movie";
              qualities = qualitySizes "Remux-1080p";
            };
            custom_formats = [
              {
                trash_ids = [
                  "fb3ccc5d5cc8f77c9055d4cb4561dded" # Anime BD Tier 01 (Top SeaDex Muxers)
                  "66926c8fa9312bc74ab71bf69aae4f4a" # Anime BD Tier 02 (SeaDex Muxers)
                  "fa857662bad28d5ff21a6e611869a0ff" # Anime BD Tier 03 (SeaDex Muxers)
                  "f262f1299d99b1a2263375e8fa2ddbb3" # Anime BD Tier 04 (SeaDex Muxers)
                  "ca864ed93c7b431150cc6748dc34875d" # Anime BD Tier 05 (Remuxes)
                  "9dce189b960fddf47891b7484ee886ca" # Anime BD Tier 06 (FanSubs)
                  "1ef101b3a82646b40e0cab7fc92cd896" # Anime BD Tier 07 (P2P/Scene)
                  "6115ccd6640b978234cc47f2c1f2cadc" # Anime BD Tier 08 (Mini Encodes)
                  "8167cffba4febfb9a6988ef24f274e7e" # Anime Web Tier 01 (Muxers)
                  "8526c54e36b4962d340fce52ef030e76" # Anime Web Tier 02 (Top FanSubs)
                  "de41e72708d2c856fa261094c85e965d" # Anime Web Tier 03 (Official Subs)
                  "9edaeee9ea3bcd585da9b7c0ac3fc54f" # Anime Web Tier 04 (Official Subs)
                  "22d953bbe897857b517928f3652b8dd3" # Anime Web Tier 05 (FanSubs)
                  "a786fbc0eae05afe3bb51aee3c83a9d4" # Anime Web Tier 06 (FanSubs)
                  "c259005cbaeb5ab44c06eddb4751e70c" # v0
                  "5f400539421b8fcf71d51e6384434573" # v1
                  "3df5e6dfef4b09bb6002f732bed5b774" # v2
                  "db92c27ba606996b146b57fbe6d09186" # v3
                  "d4e5e842fad129a3c097bdb2d20d31a0" # v4
                  "06b6542a47037d1e33b15aa3677c2365" # Anime Raws
                  "9172b2f683f6223e3a1846427b417a3d" # VOSTFR
                  "b23eae459cc960816f2d6ba84af45055" # Dubs Only
                  "3a3ff47579026e76d6504ebea39390de" # Remux Tier 01
                  "9f98181fe5a3fbeb0cc29340da2a468a" # Remux Tier 02
                  "8baaf0b3142bf4d94c42a724f034e27a" # Remux Tier 03
                  "c20f169ef63c5f40c2def54abaf4438e" # WEB Tier 01
                  "403816d65392c79236dcb6dd591aeda4" # WEB Tier 02
                  "af94e0fe497124d1f9ce732069ec8c3b" # WEB Tier 03
                ];
                assign_scores_to = assign [
                  "Anime - Dual Audio"
                  "Anime - Original Audio"
                ];
              }
              {
                trash_ids = [
                  "b0fdc5897f68c9a68c70c25169f77447" # Anime LQ Groups
                  "064af5f084a0a24458cc8ecd3220f93f" # Uncensored
                ];
                assign_scores_to = assignScore 0 [
                  "Anime - Dual Audio"
                  "Anime - Original Audio"
                ];
              }
              {
                trash_ids = [
                  "0d91270a7255a1e388fa85e959f359d8" # FreeLeach
                ];
                assign_scores_to = assignScore 1000 [
                  "Anime - Dual Audio"
                  "Anime - Original Audio"
                ];
              }
              {
                trash_ids = [
                  "4a3b087eea2ce012fcc1ce319259a3be" # Anime Dual Audio
                ];
                assign_scores_to = assignScore 5000 [ "Anime - Dual Audio" ];
              }
              {
                trash_ids = [
                  "ed27ebfef2f323e964fb1f61391bcb35" # HD Bluray Tier 01
                  "c20c8647f2746a1f4c4262b0fbbeeeae" # HD Bluray Tier 02
                  "5608c71bcebba0a5e666223bae8c9227" # HD Bluray Tier 03
                  "c20f169ef63c5f40c2def54abaf4438e" # WEB Tier 01
                  "403816d65392c79236dcb6dd591aeda4" # WEB Tier 02
                  "af94e0fe497124d1f9ce732069ec8c3b" # WEB Tier 03
                  "e7718d7a3ce595f289bfee26adc178f5" # Repack/Proper
                  "ae43b294509409a6a13919dedd4764c4" # Repack2
                  "5caaaa1c08c1742aa4342d8c4cc463f2" # Repack3
                  "ed38b889b31be83fda192888e2286d83" # BR-DISK
                  "e6886871085226c3da1830830146846c" # Generated Dynamic HDR
                  "e204b80c87be9497a8a6eaff48f72905" # LQ (Release Title)
                  "dc98083864ea246d05a42df0d05f81cc" # x265 (HD)
                  "b8cd450cbfa689c0259a01d9e29ba3d6" # 3D
                  "bfd8eb01832d646a0a89c4deb46f8564" # Upscaled
                  "0a3f082873eb454bde444150b70253cc" # Extras
                  "cae4ca30163749b891686f95532519bd" # AV1
                  "cc5e51a9e85a6296ceefe097a77f12f4" # BCORE
                  "16622a6911d1ab5d5b8b713d5b0036d4" # CRiT
                  "2a6039655313bf5dab1e43523b62c374" # MA
                ];
                assign_scores_to = assign [ "HD - 1080p" ];
              }
              {
                trash_ids = [
                  "0d91270a7255a1e388fa85e959f359d8" # FreeLeach
                ];
                assign_scores_to = assignScore 1000 [ "HD - 1080p" ];
              }
            ];
            quality_profiles = [
              {
                name = "Anime - Dual Audio";
                reset_unmatched_scores = {
                  enabled = true;
                };
                upgrade = {
                  allowed = false;
                  until_quality = "Remux-1080p";
                };
                min_format_score = 5000;
                score_set = "anime-radarr";
                quality_sort = "top";
                qualities = [
                  {
                    name = "Remux-1080p";
                    qualities = [
                      "Bluray-1080p"
                      "Remux-1080p"
                    ];
                  }
                  {
                    name = "WEB 1080p";
                    qualities = [
                      "WEBDL-1080p"
                      "WEBRip-1080p"
                      "HDTV-1080p"
                    ];
                  }
                  {
                    name = "Bluray-720p";
                  }
                  {
                    name = "WEB 720p";
                    qualities = [
                      "WEBDL-720p"
                      "WEBRip-720p"
                      "HDTV-720p"
                    ];
                  }
                  {
                    name = "Bluray-576p";
                  }
                  {
                    name = "Bluray-480p";
                  }
                  {
                    name = "WEB 480p";
                    qualities = [
                      "WEBDL-480p"
                      "WEBRip-480p"
                    ];
                  }
                  {
                    name = "DVD";
                  }
                  {
                    name = "SDTV";
                  }
                ];
              }
              {
                name = "Anime - Original Audio";
                reset_unmatched_scores = {
                  enabled = true;
                };
                upgrade = {
                  allowed = false;
                  until_quality = "Remux-1080p";
                };
                min_format_score = 100;
                score_set = "anime-radarr";
                quality_sort = "top";
                qualities = [
                  {
                    name = "Remux-1080p";
                    qualities = [
                      "Bluray-1080p"
                      "Remux-1080p"
                    ];
                  }
                  {
                    name = "WEB 1080p";
                    qualities = [
                      "WEBDL-1080p"
                      "WEBRip-1080p"
                      "HDTV-1080p"
                    ];
                  }
                  {
                    name = "Bluray-720p";
                  }
                  {
                    name = "WEB 720p";
                    qualities = [
                      "WEBDL-720p"
                      "WEBRip-720p"
                      "HDTV-720p"
                    ];
                  }
                  {
                    name = "Bluray-576p";
                  }
                  {
                    name = "Bluray-480p";
                  }
                  {
                    name = "WEB 480p";
                    qualities = [
                      "WEBDL-480p"
                      "WEBRip-480p"
                    ];
                  }
                  {
                    name = "DVD";
                  }
                  {
                    name = "SDTV";
                  }
                ];
              }
              {
                name = "HD - 1080p";
                reset_unmatched_scores = {
                  enabled = true;
                };
                upgrade = {
                  allowed = false;
                  until_quality = "Bluray-1080p";
                };
                min_format_score = 0;
                quality_sort = "top";
                qualities = [
                  {
                    name = "Bluray-1080p";
                  }
                  {
                    name = "WEB 1080p";
                    qualities = [
                      "WEBDL-1080p"
                      "WEBRip-1080p"
                    ];
                  }
                  {
                    name = "Bluray-720p";
                  }
                ];
              }
            ];
          };
        };
      };
    };
}
