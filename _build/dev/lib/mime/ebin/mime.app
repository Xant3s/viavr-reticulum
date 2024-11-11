{application,mime,
             [{compile_env,[{mime,[types],
                                  {ok,#{<<"application/json">> => [<<"json">>],
                                        <<"application/vnd.api+json">> =>
                                            [<<"json-api">>],
                                        <<"application/vnd.pgrst.object+json">> =>
                                            [<<"json">>],
                                        <<"application/vnd.spoke.scene">> =>
                                            [<<"spoke">>],
                                        <<"application/wasm">> => [<<"wasm">>],
                                        <<"model/gltf+json">> => [<<"gltf">>],
                                        <<"model/gltf-binary">> =>
                                            [<<"glb">>]}}}]},
              {applications,[kernel,stdlib,elixir,logger]},
              {description,"A MIME type module for Elixir"},
              {modules,['Elixir.MIME']},
              {registered,[]},
              {vsn,"2.0.3"},
              {env,[]}]}.
