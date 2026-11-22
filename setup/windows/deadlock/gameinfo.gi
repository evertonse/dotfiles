//      If you would like to donate as a means of showing thanks I have a kofi.     \\
//      https://ko-fi.com/sqooky                                                    \\
//           ...       ....       
// ..................................................
// ...................+%%%%=.........................
// .................=%......%%.......................
// .................%........:%......................
// .................%.........-%.....................
// ..................%-........%:....................
// ....................%%......-%......+%%%%%%=......
// ......................%%.....%..:%%=........%%....
// ..................=%%%***+...%*%-............%+...
// ................%#...........................#+...
// ..............+%...:%%%.....................#%....
// .............:%.....%%%...........%-..=##%%+......
// .............#+...............:=...%..............
// .............#+..............+%%%:.+#.............
// .......=%#*#%%%.......:-=...........%.............
// .......%......-%...................*#.............
// .......%:........#................+%..............
// .........#%%%%#:.................%%...............
// ............#%:.........+#+=+#%%-.................
// ......---...%................:%%#.................
// ....-%....:#%............+.......%=...............
// .....#%:..................%%:.....%...............
// ........#%%+....%:........%.=%+.+%................
// ..................%*-....#%:......................
// ...................+%+.....:%=....................
// ......................*%%:...%....................
// BOOT'S MAX FPS CONFIG
// Made by boot

// As much as I would love to say I did this alone, I did not. These are the amazing people who deserve as much praise as I, if not more
//- Sqooky:             I am the primary developer and maintainer of the project, but without everyone else here this project would not be maintained to this degree
//- JasperP:            My personal hero.
//- Artemon121:         Made the Citadel cvar unhider, which helped Abdalla fetch cvars and test in-game.  
//- Boot:               Provided the csm cvars which had a notable performance improvement.  
//- Brullee:            Removed fake cvars, redundant commands, added cvarlist.md, and reformatted config.  
//- Dacooder:           Made a wonderful video highlighting me and the config.  
//- Kaizuchaneru:       While not directly invovled in the deveopment, they tested most cvars.  
//- Kin:                Did an insane amount of benchmarking unprompted.  
//- Maihdenless:        Started the original OptimisationLock & its Discord.  
//- Piggy:              Let me mirror his config.  
//- Soulx:              Gave me five dollars and told me about spirolactone (fucking sick I love you).
//- Tamara Mochaccina:  Contributed vindicta scope fix and the fog fix.  

"GameInfo"
{
	game 		"citadel"
	title 		"Citadel"
	type		multiplayer_only
	nomodels 1
	nohimodel 1
	nocrosshair 0
	hidden_maps
	{
		"test_speakers"			1
		"test_hardware"			1
	}
	nodegraph 0
	perfwizard 0
	tonemapping 0
	GameData	"citadel.fgd"

	Localize
	{
		DuplicateTokensAssert	1
		DisallowTokenContexts	1
	}

	SupportedLanguages
	{
		"brazilian" "3"
		"czech" "3"
		"english" "3"
		"french" "3"
		"german" "3"
		"italian" "3"
		"indonesian" "3"
		"japanese" "3"
		"koreana" "3"
		"latam" "3"
		"polish" "3"
		"russian" "3"
		"schinese" "3"
		"spanish" "3"
		"thai" "3"
		"turkish" "3"
		"ukrainian" "3"
	}

	FileSystem
	{
		//
		// The code that loads this file automatically does a few things here:
		//
		// 1. For each "Game" search path, it adds a "GameBin" path, in <dir>\bin
		// 2. For each "Game" search path, it adds another "Game" path in front of it with _<language> at the end.
		//    For example: c:\hl2\cstrike on a french machine would get a c:\hl2\cstrike_french path added to it.
		// 3. If no "Mod" key, for the first "Game" search path, it adds a search path called "MOD".
		// 4. If no "Write" key, for the first "Game" search path, it adds a search path called "DEFAULT_WRITE_PATH".
		//

		//
		// Search paths are relative to the exe directory\..\
		//
		SearchPaths
		{
			Game		citadel/grimoire
			Game		citadel/addons
			Game_UILanguage		citadel_*LANGUAGE*
			// These are optional language paths. They must be mounted first, which is why there are first in the list.
			// *LANGUAGE* will be replaced with the actual language name. If not running a specific language, these paths will not be mounted
			Game_Language		citadel_*LANGUAGE*

			// These are optional low-violence paths. They will only get mounted if you're in a low-violence mode.
			Game_LowViolence	citadel_lv

			Mod					citadel
			Write				citadel
			Game				citadel
			Game				core
			Mod		core
			Write		core
		}
	}

	MaterialSystem2
	{
		RenderModes
		{
			game Default
			game Forward
			game Deferred
			game Outline
			game Depth
			game FrontDepth

			dev ToolsVis // Visualization modes for all shaders (lighting only, normal maps only, etc.)
			dev ToolsWireframe // This should use the ToolsVis mode above instead of being its own mode\

			tools ToolsUtil // Meant to be used to render tools sceneobjects that are mod-independent, like the origin grid
		}
	}

	MaterialEditor
	{
		"DefaultShader" "environment_texture_set"
	}

	NetworkSystem
	{
		BetaUniverse
		{
			FakeLag			0
			FakeLoss		0
			//FakeReorderPct 0.05
			//FakeReorderDelay 10
			//FakeJitter "low"
			// Turning off fake jitter for now while I work on making the CQ totally solid
			FakeReorderPct 0
			FakeReorderDelay 0
			FakeJitter "off"
		}

		"UseSerializedEntityPool" "1"
		"SkipRedundantChangeCallbacks"	"1"
	}

	RenderSystem
	{
		IndexBufferPoolSizeMB                       "32"
		VertexBufferPoolSizeMB                      "32"
		UseReverseDepth                             "1"
		Use32BitDepthBuffer                         "0"
		Use32BitDepthBufferWithoutStencil           "0"
		SwapChainSampleableDepth                    "1"
		VulkanMutableSwapchain                      "1"
		"LowLatency"								"1"
		"VulkanOnly_Linux"      					"1"
		"VulkanRequireSubgroupWaveOpSupport"		"1"
		"VulkanRequireDescriptorIndexing"			"1"	[ !$OSX ]
		"VulkanSteamShaderCache" "1"
		"VulkanSteamAppShaderCache" "1"
		"VulkanSteamDownloadedShaderCache" "1"
		"VulkanAdditionalShaderCache" "vulkan_shader_cache.foz"
		"VulkanStagingPMBSizeLimitMB" "384"
		"GraphicsPipelineLibrary"	"1"
		"VulkanOnlyTestProbability" "0"
		"VulkanDefrag"				"1"
		"MinStreamingPoolSizeMB"	"1024"
		"MinStreamingPoolSizeMBTools" "2048"
	}

	NVNGX
	{
		AppID 103371621
		SupportsDLSS 1
		ReflexLateWarp 1
	}

	Engine2
	{
		HasModAppSystems 1
		Capable64Bit 1
		URLName citadel
		RenderingPipeline
		{
			SupportsMSAA 0
			DistanceField 1
		}
		PauseSinglePlayerOnGameOverlay 1
		PauseOnCtrlConsole 0
		DefensiveConCommands 1
		DisableLoadingPlaque 1
		LocalServerClientAccess 1

		"MapMaxCoord" "32768"
	}

	ContentBuilder
	{
		ResourceCompilerDirectXUsesWARP "0"
	}

	SoundSystem
	{
		SteamAudioEnabled            "1"
		WaveDataCacheSizeMB          "256"
		"UsePlatTime"            "1"
	}
	Sounds
	{
		HierarchicalEncodingFiles	 "1"
	}


	ToolsEnvironment
	{
		"Engine"	"Source 2"
		"ToolsDir"	"../sdktools"	// NOTE: Default Tools path. This is relative to the mod path.
	}

	pulse
	{
		"pulse_enabled"					"1"
	}

	Hammer
	{
		"fgd"					"citadel.fgd"	// NOTE: This is relative to the 'game' path.
		"GameFeatureSet"		"Citadel"
		"DefaultSolidEntity"	"trigger_multiple"
		"DefaultPointEntity"	"info_player_start"
		"NavMarkupEntity"		"func_nav_markup"
		"OverlayBoxSize"			"8"
		"TileMeshesEnabled"			"1"
		"RenderMode"				"ToolsVis"
		"CreateRenderClusters"		"1"
		"DefaultMinDrawVolumeSize"	"2048"
		"DefaultMinTrianglesPerCluster"	"16384"
		"TileGridSupportsBlendHeight"	"1"
		"TileGridBlendDefaultColor"	"0 255 0"
		"LoadScriptEntities" "0"
		"UsesBakedLighting" "1"
		"UseAnalyticGrid" "0"
		"SupportsDisplacementMapping" "0"
		"SteamAudioEnabled"				"1"
		"LatticeDeformerEnabled"		"1"
		"ShadowAtlasWidth" "0"
		"ShadowAtlasHeight" "0"
		"TimeSlicedShadowMapRendering" "0"
	}

	SoundTool
	{
		"DefaultSoundEventType" "src1_3d"

		SoundEventBaseOptions
		{
			"Base.Announcer.VO.2d" ""
			"Base.World.VO.Emitter.3d" ""
			"Base.Hero.VO.Ping.2d" ""
			"Base.Hero.VO.2d" ""
			"Base.Hero.VO.3d" ""
			"Base.Hero.VO.Ability.3d" ""
			"Base.Hero.VO.Ultimate.3d" ""
			"Base.Hero.VO.Dash.3d" ""
			"Base.Hero.VO.Effort.3d" ""
			"Base.Hero.VO.Pain.3d" ""
			"Base.Hero.VO.Melee.3d" ""
			"Base.Hero.VO.Death.3d" ""
		}
	}

	RenderPipelineAliases
	{
	}

	ResourceCompiler
	{
		ForceVulkanForMapBuild 1

		DefaultMapBuilders
		{
			"bakedlighting"	"1"
			"envmap"	"0"
			"nav"		"1"
			"sareverb"      "0"
			"sapaths"	"0"
			"sacustomdata"	"1"
		}

		GameSpecificPostMapBuildSteps
		{
			"pve_nav_cache"	"1"
		}

		MeshCompiler
		{
			OptimizeForMeshlets 1
			TrianglesPerMeshlet 64
			UseMikkTSpace 1
			EncodeVertexBuffer 1
            EncodeVertexBufferVersion 1
            EncodeVertexBufferLevel 3
			EncodeIndexBuffer 1
			SplitDepthStream 1
		}

		WorldRendererBuilder
		{
			VisibilityGuidedMeshClustering      "1"
			MinimumTrianglesPerClusteredMesh    "8192"
			MinimumVerticesPerClusteredMesh     "8192"
			MinimumVolumePerClusteredMesh       "8192"
			MaxPrecomputedVisClusterMembership  "96"
			MaxCullingBoundsGroups              "128"
			UseAggregateInstances				"1"
			AggregateInstancingMeshlets			"1"
			BakePropsWithExtraVertexStreams		"1"
			MergeTranslucents					"1"

			BakePrecomputedShadows				"1"
			BakePrecomputedShadowsForDirectionalLights "0"
			BakePrecomputedDepthPyramids		"0"
			PrecomputedShadowmapAtlas			"1"
			PrecomputedShadowmapAtlasBorder		"1"
			PrecomputedShadowmapResolutionDefault "128"
		}

		BakedLighting
		{
			Version 5
			ImportanceVolumeTransitionRegion 512
			LightmapChannels
			{
				direct_light_shadows 1
				debug_chart_color 1
				directional_irradiance_sh2_dc 1

				directional_irradiance_sh2_lum
				{
					CompressedFormat DXT1
				}
			}
			LightmapGutterSize 2
			UseStaticLightProbes 0
			LPVAtlas 1
		}

		SteamAudio
		{
			ReverbDefaults
			{
				GridGenerationType	"0"
				FilterUsingVolumes	"1"
				FilterUsingNavMesh	"0"
				GridSpacing			"3.0"
				HeightAboveFloor	"1.5"
				RebakeOption		"0"
				NumRays				"32768"
				NumBounces			"64"
				IRDuration			"1.0"
				AmbisonicsOrder		"1"
				ClusteringEnabled	"0"
				ClusteringCubemapResolution	"16.0"
				ClusteringDepthThreshold	"10.0"
			}
			PathingDefaults
			{
				GridGenerationType	"0"
				FilterUsingVolumes	"1"
				FilterUsingNavMesh	"0"
				GridSpacing			"3.0"
				HeightAboveFloor	"1.5"
				RebakeOption		"0"
				NumVisSamples		"1"
				ProbeVisRadius		"0"
				ProbeVisThreshold	"0.1"
				ProbeVisPathRange	"1000.0"
			}
			CustomDataDefaults
			{
				GridGenerationType	"0"
				FilterUsingVolumes	"1"
				FilterUsingNavMesh	"1"
				GridSpacing		"6"
				HeightAboveFloor	"1.5"
				RebakeOption		"0"
				BakeOcclusion		"0"
				BakeDimensions		"1"
				BakeMaterials		"0"
				OcclusionPathing			"1"
				OcclusionReflection			"0"
				OcclusionReflectionRays		"16384"
				OcclusionReflectionBounces	"16"
				DimensionsOutsideThreshold	"0.02"
			}
			ProbeGenerationVolumeDefaults
			{
				Spacing			"3.0"
				Height			"1.5"
				HeightSpacing		"12"
				UseForReverb		"0"
				UseForPathing		"0"
				UseForCustomData	"1"
				FilterUsingVolumes	"1"
				FilterUsingNavMesh	"1"
			}
		}
		SoundEventScripts
		{
			OmitMetadataAndLineText "1"
		}
		SoundStackScripts
		{
			CompileStacksStrict "1"
		}
		VisBuilder
		{
			MaxVisClusters "4096"
			PreMergeOpenSpaceDistanceThreshold "128.0"
			PreMergeOpenSpaceMaxDimension "2048.0"
			PreMergeOpenSpaceMaxRatio "8.0"
			PreMergeSmallRegionsSizeThreshold "20.0"
		}

		VDataLocalization
		{
			GameOutputPath	"resource/localization/citadel_vdata"
			TokenPrefix		"Citadel_VData_"
		}

		TextureCompiler
		{
			//Compressor              "lz4"
			//CompressMipsOnDisk      "1"
			//CompressMinRatio        "95"
			AllowNP2Textures		"1"
			AllowPanoramaMipGeneration	"1"
			//PublicToolsDefaultMaxRes "2048"
		}
	}

	Source1Import
	{
		// this is just copied from the left4dead3 gameinfo.gi
		"forcevtxfileupconvert" 1
	}

	WorldRenderer
	{
		EnvironmentMaps				1
		EnvironmentMapFaceSize			256
		EnvironmentMapRenderSize		1024
		EnvironmentMapFormat			BC6H
		EnvironmentMapPreviewFormat 		BC6H
		EnvironmentMapColorSpace		linear
		EnvironmentMapMipProcessor		GGXCubeMapBlur
		// Build cubemaps into a cube array instead of individual cubemaps.
		EnvironmentMapUseCubeArray              1
		EnvironmentMapCacheSizeTools            300
		BindlessSceneObjectDesc			CitadelBindlessDesc
		GrassCastsShadows		        0
		LPVEdgeBlending                         0
	}

	SceneSystem
	{
		GpuLightBinner 1
		FogCachedShadowAtlasWidthTools 2048
		FogCachedShadowAtlasHeightTools 2048
		FogCachedShadowTileSizeTools 128
		GpuLightBinnerSunLightFastPath 1
		CSMCascadeResolution 2048
		SunLightManagerCount 0
		SunLightManagerCountTools 0
		DefaultShadowTextureWidth 6144
		DefaultShadowTextureHeight 6144
		DynamicShadowResolution 1

		TransformTextureRowCount	1024
		TransformTextureRowCountToolsMode 6144
		SunLightMaxCascadeSize		4
		SunLightShadowRenderMode	Depth
		"NonTexturedGradientFog"	"0"
		"CubemapFog"	"0"
		"VolumetricFog"	"0"
		FrameBufferCopyFormat R11G11B10F
		Tonemapping 0

		WellKnownLightCookies
		{
			"blank" "materials/effects/lightcookies/blank.vtex"
			"flashlight" "materials/effects/lightcookies/flashlight.vtex"
		}

		ComputeShaderSkinning 1
	}

	NavSystem
	{
		"NavTileSize" "128.0"
		"NavCellSize" "1.5"
		"NavCellHeight" "2.0"

		// Hull definitions live in scripts/nav_hulls.vdata
		// Preset definitions live in scripts/nav_hulls_presets.vdata
		"NavHullsPreset" "default"

		"NavRegionMinSize" "8"
		"NavRegionMergeSize" "20"
		"NavEdgeMaxLen" "1200"
		"NavEdgeMaxError" "51.0"
		"NavVertsPerPoly" "4"
		"NavDetailSampleDistance" "120.0"
		"NavDetailSampleMaxError" "2.0"
		"NavSmallAreaOnEdgeRemovalSize" "81.0"
	}

	AnimationSystem
	{
		"DisableServerInterpCompensation"	"1"
		"DisableAnimationScript" 	"1"
		"ServerPoseRecipeHistorySize"	"60"
		"ClientPoseRecipeHistorySize"	"60"

	}

	ModelDoc
	{
		"models_gamedata"			"models_gamedata.fgd"
		"features"					"animgraph;modelconfig;gamepreview;wireframe_backfaces;distancefield"
	}

	Particles
	{
		"EnableParticleShaderFeatureBranching"	"1"
		"Float16HDRBackBuffer" "1"
		"PET_SupportFadingOpaqueModels" "1"
		"BindlessParticleShader" "1"
		"Features" "non_homogenous_forward_layer_only"
	}

	Physics
	{
		"EnableWorldCompounds"			"1"
	}

	ConVars
	{

///
		// CompLock Pack Builder
		"citadel_damage_text_batching_window_individual" "2"
		"citadel_unit_status_healthbar_highlight_speed" "100"
        "panorama_panel_occlusion" "0" //  If you are having flickering issues still with the HUD you most likely aren't using our (complock) gameinfo that has the convar  
         // panorama_panel_occlusion   "true" // According to John Valve this is an optimization feature that stops rendering of panels underneath the top level. [def: "true"]



		"cl_generate_postdataupdatepreserved" "false"
		"panorama_min_comp_layer_cache_cost" "0"
		"citadel_damage_text_cumulative_mode" "1"

		"r_impacts_alt_orientation" "false"
		"r_monitor_3dskybox" "0"


		"panorama_comp_layer_lru_lifetime" "4"
		
		"v8_maximum_heap_size_mb" "1024"
		"citadel_camera_use_vmdl_flatten_horizontal" "false"
		"citadel_camera_listening_offset" "-1"
		"citadel_camera_pitch_default" "0"
		"citadel_camera_see_distance_max" "7000"
		"citadel_camera_soft_collision" "0"
		"citadel_camera_soft_collision_multi_thread" "0"
		"rpg_camera_yaw" "0"
		"cc_captiontrace" "0"
		"default_fov" "0"
		"viewmodel_fov" "0"
		"r_drawviewmodel" "false"

		"cl_interp_ratio" "0"

		"nav_gen_connect_dist_a" "2.0"


		"audio_enclosure_calc_enabled"		"0"
		"phys_agg_world_compounds" "0"

/// COMPLOCK

//      If you would like to donate as a means of showing thanks I have a kofi.     \\
//      https://ko-fi.com/sqooky                                                    \\

// ---------------- GAMEINFO CONFIG OptimizationLock -- ver. 2 --------------- \\
            // Check here for updates: https://gamebanana.com/mods/656341 \\
           // Downloaded from: https://github.com/Sqooky/OptimizationLock  \\
          // In-Depth Tutorial: https://www.youtube.com/watch?v=zC3wBYY98vU \\


// Press ctrl+f and type * to highlight the more visually impactful commands that you could adjust
// ================ Preferences ================

// --- 1. Outlines ---
citadel_boss_glow_disabled                  "1"             // Disables boss and walker glow/highlight effect.                  [def: "0]
citadel_player_glow_disabled                "0"             // Disables player glow/highlight effect when pinged.               [def: "0"]
citadel_player_outline_enemies              "true"          // turn off enemy outline DOES NOT BREAK BACKSTABBER OR PING THRU WALL
citadel_trooper_friendly_glow_disabled      "false"         // was false doesnt work btw
citadel_trooper_glow_disabled               "0"             // 1 = Disable friendly/enemy minion glow.                          [def: "0"]
citadel_trooper_outline_enabled             "true"          // turn off trooper outline
cl_glow_brightness                          "0"             // default 1
r_citadel_npr_force_solid_outline           "true"          // Causes odd visual bugs with dragons and neutrals when set to true    [def: "false"]
r_citadel_npr_outlines                      "true"          // Enable outlines on enemy players.                                [def: "true"]
// r_citadel_npr_outlines_max_dist             "600"           // Limits outline distance to reduce unnecessary processing.        [def: "1000"]
r_citadel_selection_outline2_alpha          "255"           // Outlines on enemy players and abilities on a scale of 0-1.       [def: "0.8"]

citadel_unit_status_allies_see_thru_walls              "true" // Do you want to see allied player outlines through walls          [def: "true"]
citadel_unit_status_allies_see_thru_walls_max_distance "40"   // How far to make allied players' unit status show through walls.  [def: "0"] (0 means no limit)
citadel_unit_status_dpi                                "10"   // This increases the size of the health bar. Unfortunately I think this lowers performance. A shame. [def: "10"]

// --- 2. Field of View ---
// citadel_camera_hero_fov                     "100"            // The field of view angle of the camera when following a hero.     [def: "90"]
r_aspectratio                               "2.3"          // 1.75=80fov | 2.15=90fov | 2.49=100fov (every .15 interval = 5 fov). 

// --- 3. HUD ---

citadel_crosshair_hit_marker_duration       "0.45"          // Removes the hitmarker when shooting people.                      [def: "0.1"]
//citadel_damage_text_batching_window_ability     "1001"  // How long to wait until batching damage text.


        citadel_distance_mouse_move_for_minimap_drawing "1"     // this command makes drawing on the minimap more precise so you can actually doodle on it :D makes me happy [def: "15"]
        citadel_hideout_ball_show_juggle_count          "1"     // Shows a fun juggle count minigame for hideout ball.              [def: "0"]
        citadel_hud_objective_health_debug_show_midboss "false" // This makes midboss' health bar visible whenever it's able to be rendered. I like it, you might not [def: "false"]
        citadel_hud_objective_health_enabled            "2"     // 0=Off, 1=Shrines, 2=T1/T2, 3=Barracks.                           [def: "2"]
        // citadel_unit_status_old_update_rate             "15"    // How frequently health bars can update. Lowering it should improve performance    [def: "30"]
        citadel_unit_status_single_bar_mode             "false" // This makes the v2 halth bar be one bar as opposed to multiple, which I find more easily readable [def: "false"]
        // citadel_unit_status_use_new                     "true"  // This uses new Health Bar, to use old Health Bar change "true" to "false".                    [def: "false"]
        // citadel_unit_status_use_v2                      "0"     // Set to 1 to enable the new health bar that allows you to  see enemy stamina.                 [def: "0"]
        citadel_unit_status_use_v2_for_nonplayers       "0"     // Set to 1 to enable the new health bar but for troopers, objs, and camps.                     [def: "0"]

citadel_damage_offscreen_indicator_disabled "1"             // The little trooper portraits that show up behind walls.          [def: "true"]
citadel_damage_report_enable                "1"             // Enables/Disables incoming/outgoing damage tab (tuning this off is very questionable but okay). [def: "1"]
// citadel_damage_text_lifetime                "0.5"           
citadel_damage_text_show_effectiveness      "0"             // Shows extra “effectiveness” info in damage text (e.g., resist/weakness style feedback). [def: "0"]
citadel_hideout_ball_show_juggle_fx         "1"             // Shows juggle visual FX for hideout ball minigame.                [def: "0"]
citadel_hud_objective_health_enabled        "2"             // 0=Off, 1=Shrines, 2=T1/T2, 3=Barracks.                           [def: "2"]
citadel_hud_objective_health_idle_timeout   "4"             
//citadel_in_world_item_panel_dpi             "0.25"          
citadel_minimap_use_canvas_for_neutrals     "0"             // Uses an alternate “canvas” rendering path for neutral icons on the minimap (render path toggle). [def: "1"]
citadel_minimap_use_canvas_for_shop         "0"             // Uses an alternate “canvas” rendering path for shop icons on the minimap (render path toggle). [def: "1"]
citadel_portrait_world_renderer_off         "true"          // Set true to disable hero hud
// citadel_show_new_damage_feedback_numbers    "0"             // Set 1 to enable
// hcitadel_unit_status_delta_decay_delay       "0"             
// citadel_unit_status_delta_decay_rate        "10"            
// citadel_unit_status_old_update_rate         "15"            // might fuck with health bars
// citadel_unit_status_use_new                 "0"             // This uses new Health Bar, to use old Health Bar change "true" to "false".    [def: "0"]
r_citadel_glow_health_bars                  "false"         // default true

// --- 4. Lighting & Shadows ---
lb_enable_baked_shadows                     "0"             // *Disables baked shadows (game looks bright if this is on while stationary lights = 1). [def: "1"]
lb_enable_dynamic_lights                    "0"             // *Disables dynamic lights eg. walker, shop, tp, character abilities etc. (hero silhouettes go dark in menus as a side effect) [def: "1"]
lb_enable_lights                            "0"             // was 1
lb_enable_stationary_lights                 "0"             // *Disables stationary lights (map looks flatter but more performant).         [def: "1"]
lb_enable_sunlight                          "false"         // Default: true SceneSystem/LightBinner/Enable Sunlight

// --- 5. Skybox Rendering ---
fog_enableskybox                            "0"             
r_draw3dskybox                              "0"             // Enables drawing the 3D skybox layer (distant geometry).         [def: "1"]
r_drawskybox                                "0"             // Can't be changed anymore                                             [def: "true"]

// --- 6. FPS Caps & Minimized Throttling ---
engine_low_latency_sleep_after_client_tick  "1"             // Sleeps strategically after client tick to reduce latency/stutter (low-latency pacing). [def: "false"]
engine_no_focus_sleep                       "0"             // Milliseconds the engine sleeps per frame when unfocused (0 = no sleep, not recommended for low-end PC). [def: "20"]
fps_max                                     "0"             // Max FPS while in game, limit fps to your monitor refresh rate. [def: "400"]
panorama_max_fps                            "15"            // Menu FPS.                                                        [def: "120"]
panorama_max_overlay_fps                    "15"            // Fps In the settings/esc menu.                                    [def: "60"]

// --- 7. Object Culling ---

r_size_cull_threshold                       "1.2"           // *Culls small objects sooner based on screen size threshold (higher = more culling). [def: "0.8"]
// --- 8. Camera Tweaks ---

citadel_melee_shake_duration "0"
// citadel_camera_soft_collision_angle         "75"    //                                                                  [def: "75"]
citadel_camera_wobble_disable               "true"  // I believe this disables the camera wobble when heavy melee'd or talking walker/guardian damage. I like it
// citadel_melee_shake_amplitude               "0"     // I believe this properly disables the camera shake on heavy melee                 [def: 0.55]

engine_accurate_input_processing_delta_time "true"  // When true, elapsed time given to the input processing will be the time elapsed since the last input processing. This is only relevant when input is processed multiple times per frame ( i.e. multiple ticks per frame) [def: false]
r_citadel_clip_sphere_min_opacity           "0"     // Removes the blur from the pinhole camera                         [def: "40"]

// cam_idealdelta                          "0"
// cam_ideallag                            "0"
citadel_camera_height                   "0"
// citadel_camera_height_ceiling_distance  "0"
// citadel_shoot_forward_offset            "0"
// citadel_stuck_camera_trace_extra_length "0"
// citadel_tightcamera_alternative         "1"
// nav_edit_use_camera                     "0"


// --- 9. Texture Quality ---
// mat_set_shader_quality                      "0"             // Force shader quality setting (valid values are 0 or 1).          [def: null]
// r_fallback_texture_lod_scale                "4"             
// r_texture_budget_dynamic                    "1"             // Dynamic texture budget adjustment
r_texture_budget_threshold                  "0.7"           // Reduce texture memory pool size when this percentage of the budget is full. [def: "0.8"]
r_texture_budget_update_period              "0.5"           // Time (in seconds) between updating texture memory budget.        [def: "0.1"]
// r_texture_lod_scale                         "4"             // default: 1
// r_texture_pool_reduce_rate                  "512"           
// // r_texture_pool_size                         "256"           // either 256 or 512
// r_texture_stream_max_resolution             "128"           
r_texture_stream_mip_bias                   "4"             // Worth adjusting, practically how good your textures will look.
// r_texture_stream_resolution_bias            "0.01"          

// --- 8. Texture Quality ---
r_texture_stream_mip_bias      "4"   // Worth adjusting, practically how good your textures will look.   [def: "1"]
r_texturefilteringquality      "0"   // Texture filtering, has very low fps impact. 0: Bilinear, 1: Trilinear, 2: Aniso 2x, 3: Aniso 4x, 4: Aniso 8x, 5: Aniso 16x

// ================ IMPORTANT ================
thread_pool_option "2" // was 2 If I understand correctly, this should be how threads are handled relative to the game, but there isn't a clear indication of what changing it even does. For now I have it at -1 which is the default, but your mileage may vary. [def: "-1"]
// 1 gives "GlobalThreadPoolMode" "efficiency"
// 2 removes it from boot.vcfg
// 3 gives "GlobalThreadPoolMode" "undifferentiated"
// 4 gives "GlobalThreadPoolMode" "auto_threads"
// 5 removes it from boot.vcfg
// 6 gives "GlobalThreadPoolMode" ""max_threads"
// 7-10 removes it from boot.vcfg

        // -1 Default
        // -2 removes it from boot.vcfg

// --- 10. Render Distance ---
r_farz                                      "7000"          // This controls the far clipping plane, ie building/player popin   [def: "-1"]
r_mapextents                                "4500"          // Far clipping plane, this will make buildings pop in and out      [def: "16384"] damn that's an oddly specific number
sv_waterdist                                "0"             

// ================ IMPORTANT ================ 
// Particle systems larger than this in every dimension skip culling to save CPU.  They will be drawn anyway 
// So particle culling is handled by the CPU in deadlock, if you have GPU overhead to spare, consider lowering this value. 
r_particle_max_size_cull                    "1600"          // 0 = DO NOT remove large particles (to see ultimates!). [def: "1200"], try 1600 and 1200

// ================ UI ================
closecaption                                "false"         // I assume this does what it says on the tin                       [def: "false"]
hud_free_cursor                             "0"             // Reduces UI input delay in minimap/spectator modes (not sure if this is true)
mm_idle_enabled                             "false"         
mm_idle_show_warning_at_s                   "999"           // How many seconds to wait before showing the idle warning dialog
panorama_allow_transitions                  "false"         // Turns off UI anim (shop,etc)                                     [def: "1"]
panorama_async_compute_mipgen               "1"             
panorama_disable_blur                       "1"             // Disables UI blur effects in the UI.                              [def: "0"]
panorama_temp_comp_layer_min_dimension      "128"           // Based on the name I'm implied to believe this is the minimum size for panorama compositing, ie blur, rounded corners, etc. [def: "512"]
panorama_transition_time_factor             "2"             // faster transition for the stuff that doesnt use animation
panorama_use_new_occlusion_invalidation     "1"             // SPOOKY TESTING CONVARS HAS IT SET TO ZERO
r_citadel_enable_pano_world_blur            "false"         // Default: true Enable world-blur style

panorama_disable_box_shadow "true"  // Disables UI box shadows in the UI (less GPU/UI cost).            [def: "false"]
r_dashboard_render_quality "1"    // Sets dashboard/UI render quality (lower = cheaper UI rendering). [def: "1"]

// ================ Shadows ================
cl_globallight_shadow_mode                  "0"             // No idea. It is disabled based on the name.                       [def: "2"]
lb_barnlight_shadow_use_precomputed_vis     "0"             
lb_barnlight_shadowmap_scale                "0.01"          // Scale for computed barnlight shadowmap size (lower = cheaper).   [def: "1"]
lb_csm_cascade_size_override                "0.25"          // Enables overriding CSM cascade sizing rules (forces engine to use override values). [def: "1536"]
lb_csm_cross_fade_override                  "0"             
lb_csm_distance_fade_override               "0"             
lb_csm_draw_alpha_tested                    "0"             // Prevents alpha-tested geometry from being included in CSM passes (cheaper, possible missing leaf/fence shadows). [def: "1"]
lb_csm_draw_translucent                     "0"             // Prevents translucent objects from rendering into CSM (cheaper, fewer shadow details). [def: "1"]
lb_csm_override_staticgeo_cascades          "0"             // Disables realistic static cascades/ shadows from being cast around dynamic shadows such as heroes, uses low quality baked shadows instead. [def: "1"]
lb_csm_override_staticgeo_cascades_value    "0"             // Base range of static cascade affects around player shadows. (-1 = minimal/disabled override behavior). [def: "-1"]
lb_csm_receiver_plane_depth_bias            "0.00002"       
lb_csm_receiver_plane_depth_bias_transmissive_backface "0.0002" 
lb_dynamic_shadow_penumbra                  "false"         // default true
lb_dynamic_shadow_resolution                "false"         // default true
lb_dynamic_shadow_resolution_base           "32"            // Base resolution for dynamic shadows (lower = cheaper).           [def: "1536"]
lb_dynamic_shadow_resolution_quantization   "32"            // 64
lb_enable_fog_mixed_shadows                 "0"             
lb_enable_shadow_casting                    "0"             // Disables baked shadows I believe                                 [def: "1"]
lb_mixed_shadows                            "false"         
lb_precomputed_shadowmap_enable             "false"         
lb_shadow_map_cull_empty_mixed              "true"          
lb_ssss_samples                             "0"             // Subsurface sample count                                          [def: "11"]
lb_sun_csm_size_cull_threshold_texels       "30"            // Culls tiny CSM contributions below a texel threshold (performance).              [def: "10"]
r_citadel_distancefield_shadows             "false"         // Default: true
r_citadel_gpu_culling_shadows               "true"          // Enables GPU-driven culling for shadow casters (performance).     [def: "0"]
r_citadel_shadow_quality                    "0"             // Deadlock/Citadel shadow quality level (0 = lowest).              [def: "2"]
r_citadel_shadowdb                          "256"           // Default: 2048
r_shadows                                   "0"             // Disables dynamic shadows.                                        [def: "1"]
r_size_cull_threshold_shadow                "200"           // Threshold of shadow map size percentage below which objects get culled (higher = cull more to save shadow cost). [def: "0.2"]
sc_disable_shadow_materials                 "1"             
sc_disable_spotlight_shadows                "1"             // Disables spotlight shadows.                                      [def: "0"]
sc_instanced_mesh_lod_bias_shadow           "10"            // Bias for LOD selection of instanced meshes in shadowmaps
sc_instanced_mesh_size_cull_bias_shadow     "10"            // Bias for size culling instanced meshes in shadowmaps
sparseshadowtree_disable_for_viewmodel      "1"             // Disable SST generation and runtime for viewmodel (use original CSM rendering).   [def: "1"]
sparseshadowtree_enable_rendering           "0"             // Enables Sparse Shadow Tree, rendering static geometry into shadow cascades.      [def: "0"]
sparseshadowtree_parallel_generation        "2"             
// lb_enable_envmaps                         "0"             // Gives fps but fucks up lighting

// ================ Lighting ================
cl_retire_low_priority_lights               "1"             // Replaces/drops low-priority dynamic lights when higher-priority lights are present (helps cap dlight clutter/cost). [def: "0"]
lb_cubemap_normalization_max                "1"             // Default: 32
lb_cubemap_normalization_roughness_begin    "0.01"          // Default: 0.1
lb_max_visible_barn_lights_override         "1"             
lb_max_visible_envmaps_override             "4"             // default 4 DO NOT CHANGE OR IT BREAKS GAME
mat_async_shader_load                       "1"             // I have no reason to believe the name doesn't match the function  [def: "0"]
mat_max_lighting_complexity                 "1"             // default 8
mat_tonemap_bloom_scale                     "0"             
r_arealights                                "false"         // was true
r_citadel_disable_npr_lighting              "false"         // default: false - might change to true
r_citadel_distancefield_farfield_enable     "0"             // Disables long-range distance field effects.                      [def: "1"]
r_citadel_ssao_bent_normals                 "false"         
r_citadel_ssao_denoise_passes               "0"             
r_citadel_ssao_quality                      "0"             // SSAO quality level (0 = lowest/off-ish).                         [def: "3"]
r_citadel_ssao_radius                       "0"             
r_citadel_ssao_thin_occluder_compensation   "0"             // Disables special handling for thin occluders in SSAO (cheaper).  [def: "0.5"]
r_citadel_sun_shadow_slope_scale_depth_bias "1.0"           // \\                                                               [def: "3.54"]
r_directlighting                            "true"          // Set to true to have your characters not be black in the shop     [def:"true"]
r_directional_lightmaps                     "false"         // default true
r_distancefield_enable                      "0"             // Disables/ Enables distance-field system (used by some lighting/shadowing/occlusion features). [def: "1"]
r_environment_map_roughness_range           "0.01"          // Default: 0.2 0.3 Fade region for sampling environment maps on lightmapped nonmetals... BASICALLY TURN OFF REFLECTIONS ON MAP I THINK
r_flashlightbrightness                      "0"             
r_flashlightfar                             "0"             
r_flashlightshadowatten                     "0"             
r_gbuffer_disable_npr_lighting              "true"          // might change to true
r_light_flickering_enabled                  "false"         // Enables light flicker effects where used.                        [def: "1"]
r_light_sensitivity_mode                    "true"          
r_lightmap_bicubic_filtering                "1"             // Enables bicubic filtering on lightmaps.                          [def: "1"]
// r_lightmap_size                             "4"             // Maximum lightmap resolution..                                    [def: "65536"]
// r_lightmap_size_directional_irradiance      "0"             // Sets directional irradiance lightmap data size (lower = less detail) (-1 = uses value of r_lightmap_size ). [def: "-1"]
r_multiscattering                           0 // "1"             // Enables multi-scattering lighting approximation.                 [def: "1"]
r_rendersun                                 "false"         // Disables sun lighting.                                           [def: "1"]
r_ssao                                      "0"             // Disables screen-space ambient occlusion.                         [def: "1"]
r_ssao_blur                                 "0"             
r_ssao_strength                             "0"             // AO strength multiplier (0 = no AO contribution).                 [def: "1.2"]
sc_cache_envmap_lpv_lookup                  "false"         // was true
thumper_use_plane_reflection                "false"         // Default: true
vis_sunlight_enable                         "0"             

// ================ Ragdolls ================
ai_use_async_ragdoll_fixup                  "true"          // doesnt really need tbh since ragdoll is disabled
cl_disable_ragdolls                         "1"             // Keep set to 0 - enabling this (disabling ragdolls) can cause issue with doorman's ultimate. [def: "0"]
cl_ragdoll_default_scale                    "1"             // default 1 doesnt matter since ragdoll disabled
cl_ragdoll_limit                            "-1"             // Limit of how many ragdolls can be rendered at once.              [def: "-1"]
// g_ragdoll_important_maxcount                "1"             
ragdoll_parallel_pose_control               "1"             // Multithreaded ragdoll handling, better performance (if ragdolls aren't disabled). [def: "0"]

// ================ Models ================
skeleton_instance_lod_optimization        "0" // was 1             // Enables skeleton/animation LOD optimizations (less bone work for distant models). [def: "0"]
cl_bone_cache_optimization                  "1"             
cl_fasttempentcollision                     120 // "999999"        // Limits/controls fast collision processing for temporary entities (impacts/tracers/etc.); higher usually = more work. [def: "5"]
cloth_sim_on_tick                           false             // Update the cloth simulation every tick                           [def: "1"]
cloth_update                                true             // Enables cloth system updates. [def: "1"]
enable_boneflex                             "false"         // Disables bone flexes (procedural facial/mesh flex drivers).      [def: "1"]
func_break_max_pieces                       "1"             // lets try 0 and 1
mesh_calculate_curvature_smooth_pass_count  "0"             
phys_threaded_cloth_bone_update             "1"             // I am inclined to believe this makes the cloth update threaded    [def: "0"]
phys_threaded_kinematic_bone_update         "1"             // I am inclined to believe this makes the cloth kinematics threaded    [def: "0"]
phys_threaded_transform_update              "1"             // Same as above                                                    [def: "0"]
pred_cloth_pos_max                          "0"             // Reduce cloth prediction was 1
pred_cloth_pos_multiplier                   "0"             // was 0.3
pred_cloth_pos_strength                     "0"             // was 0.1
pred_cloth_rot_high                         "0"             // was 0.05
pred_cloth_rot_low                          "0"             // was 0.005
pred_cloth_rot_multiplier                   "0"             // was 0.2 changing these values does fucking nothing
presettle_cloth_iterations                  "0"             // default 3
props_break_apply_radial_forces             "0"             // default: 1
props_break_max_pieces_perframe             "0.5"           // Makes boxes and troopers break into a single piece               [def: "16"]
r_hair_ao                                   "0"             // Disables hair ambient occlusion/shading pass.                    [def: "1"]
r_hair_indirect_transmittance               "false"         
r_hair_shadowtile                           "false"         
r_haircull_percent                          "100"           
r_morphing_enabled                          "false"         
r_render_hair                               "0"             
r_smooth_morph_normals                      "0"             

// ================ Visual Clarity ================
r_dopixelvisibility                       "false"         // Default true, enables or disables pixel visibility calculations
// r_draw_overlays                           "false"         // Removes the walker line on the ground too, do not recommend
citadel_per_weapon_per_surface_impact_effects "false"       
cl_impacteffects                            "0"             
cl_show_splashes                            "0"             // Disables splash effects (water/impact splashes).                 [def: "1"]
fog_enable                                  "0"             
fx_drawmetalspark                           "false"         // Default: true Draw metal spark effects.
mat_colcorrection_disableentities           "0"             // Allows entity-based color correction. [def: "0"]
mat_colorcorrection                         "1"             // Disables/ Enables color correction (game looks less vibrant when off).   [def: "1"]
r_character_decal_monitor_render_res        "64"            // default: 512
r_character_decal_resolution                "4"          // Resolution of character decal texture.                           [def: "1024"]
r_citadel_antialiasing                      "0"             // default 1
r_citadel_depthoffield_enable               "false"         
r_citadel_distancefield_blur                "false"         // default: true
r_citadel_fog_quality                       "0"             // Deadlock/Citadel fog quality (0 = lowest). [def: "1"]
r_decals                                    "1"             // Maximum number of decals allowed. (lower = fewer bullet holes/blood/impact marks). [def: "2048"]
r_decals_default_fade_duration              "0.001"         // How quickly decals (bullet holes) fade                           [def: "3"]
r_decals_default_start_fade                 "0.001"         
r_decals_max_on_deformables                 "0"             
r_decals_overlap_threshold                  "5"             
r_depth_of_field                            "0"             // Disables depth of field.                                         [def: "1"]
r_drawdecals                                1             // *Render decals.                                                  [def: "1"]
r_drawmodeldecals                           "0"             // does not exist in master convar
r_drawtracers                               "0"             
r_drawtracers_firstperson                   "0"             
r_effects_bloom                             "0"             // Disables effects bloom.                                          [def: "1"]
r_enable_cubemap_fog                        "0"             // Disables cubemap-based fog. [def: "1"]
r_enable_gradient_fog                       "0"             // Disables gradient fog. [def: "1"]
r_enable_volume_fog                         "0"             // Disables volumetric fog. [def: "1"]
r_fullscreen_gamma                          "2.2"           // recommended ppl to use this to make the game brighter, bigge number = darker
r_muzzleflashbrightness                     "0.01"          // default 0.4 idk if this does anything
r_post_bloom                                "0"             // Disables post-process bloom.                                     [def: "1"]
r_postprocess_enable                        "true"          // default true
sc_clutter_enable                           "0"             // Disables clutter props, improves visibility & FPS.               [def: "true"]
violence_ablood                             "false"         // Disables alien/other blood effects.                              [def: "1"]
violence_agibs                              "false"         // Disables alien/other gibs.                                       [def: "1"]
violence_hblood                             "false"         // Disables human blood effects.                                    [def: "1"]
violence_hgibs                              "false"         // Disables human gibs.                                             [def: "1"]
volume_fog_intermediate_textures_hdr        "0"             // See below                                                        [def: "true"]

// ================ Network ================
// cl_interp                                 "0.01"          // Client-side interpolation time (smoothing delay) for rendering other players/entities. [def: "0"]
// cl_interp_ratio                           "1"             // Multiplier that affects interpolation time (often cl_interp_ratio / cl_updaterate). [def: "0"]
// cl_predict_after_every_createmove         "0"             // Test 1 0
// cl_predictioncopy_runs                    "0"             // Put to 1 if character vibrates
net_skip_redundant_change_callbacks         "true"          // Default false, im p sure this keep pulling up report screen for some reason
cl_eye_yaw_multiplier                       "0"             
cl_parallel_readpacketentities              "1"             
// cl_parallel_readpacketentities_threshold    "2"             
cl_prediction_savedata_postentitypacketreceived "1"         
cl_resend                                   15.5 //"15"            // Delay in seconds between reconnect attempts (higher = less frequent, helps avoid kicks/timeouts on unstable connections). [def: "0.5"]
cl_smooth_draw_debug                        "0"             
cl_smoothtime                               "0.28"          // Smooth client's view after prediction error over this many seconds (Lower = snappier but more abrupt, higher = smoother but floaty). [def: "0.2"]
net_async_clientconnect                     "1"             
r_frame_sync_enable                         "0"             // was 0
sv_parallel_sendsnapshot                    "2"             

// ================ System Related ================
// engine_allow_multiple_simulates_per_frame "false"         // Default false, not sure about this one so dont change it
// engine_allow_multiple_ticks_per_frame     "0"             // Remove
// fs_async_threads                          "8"             
// mat_disable_dynamic_shader_compile        "1"             // BUGGY
battery_saver                               "0"             // Disables battery saver mode (no automatic throttling).                   [def: "0"]
cpu_level                                   "1"             // CPU level.                                                               [def: "2"]
enable_priority_boost                       "1"             
engine_max_ticks_to_simulate                "33"            // Max number of ticks to simulate per frame, after which simulation will start to slow down compared to real time. [Def: "-1"]
gpu_level                                   "2"             // GPU level literally doesn't matter, gets set to 2 in the engine
gpu_mem_level                               "1"             // GPU Memory level.                                                        [def: "2"]
r_low_latency                               "1"             // This acts as the convar which enables low latency, hardware dependent    [def: "1"]
think_limit                                 "10"            // Limits how much “think” time/entities can process per tick (CPU cap).    [def: "10"]

// ================ Input ================
cl_input_enable_raw_keyboard                "1"             // Enables raw keyboard input handling (more direct input path).[def: "0"]
m_rawinput                                  "1"             

// ================ Particles ================
cl_aggregate_particles                      "1"
cl_particle_batch_mode                      "1"             // Has a range of 1 or 2, 2 will make celeste's auto rebound look weird and 0 will make them not batch [def: "1"]
cl_particle_fallback_base                   "10"            // Base for falling back to cheaper effects under load.             [def: "0"] 
cl_particle_fallback_multiplier             "10"            // Multiplier for falling back to cheaper effects under load.       [def: "0"]
//cl_particle_max_count                       "0"             // Maximum allowed particles. Setting it too low will cause issues. With flooding from the console.  [def: "0"]
cl_particle_sim_fallback_base_multiplier    "100"           // How aggressive the switch to fallbacks will be depending on how far over the cl_particle_sim_fallback_threshold_ms the sim time is.  Higher numbers are more aggressive. [def: "5"] 
cl_particle_sim_fallback_threshold_ms       "0.001"             // Amount of simulation time that can elapse before new systems start falling back to cheaper versions [def: "6"] 
particle_cluster_nodraw                     "1"             // Skips drawing particle “clusters”/grouped particle batches (performance, fewer small effects). [def: "0"]
particle_cluster_use_collision_hulls        "false"         // REPLICATED CONVAR, MIGHT NEED TO MATCH WITH SERVER
r_RainParticleDensity                       "0"             // Density of Particle Rain 0-1.                                    [def: "1"]
r_citadel_screenspace_particles_full_res    "0"
r_draw_particle_children_with_parents       "0"             // I believe this handles the drawing of little visual flourish particles. [def: "-1"]
r_drawparticles                             "true"          // default: true - might change to false again
r_limit_particle_job_duration               "1"             // Seems to help with particle clutter, although I am not sure.             [def: "false"]
r_particle_batch_collections                "true"          // Batches collections of particles, typically batch rendering is faster so this is set to true. [def: "false"]
r_particle_cables_cast_shadows              "0"             // Disables shadow casting from cable/rope-like particle effects. [def: "1"]
r_particle_cables_render                    "false"         // default true break lash ult, might need to set back to 1
r_particle_cables_render_meshlets           "0"             
r_particle_max_detail_level                 "0"             // The maximum detail level of particle to create.                  [def: "3"]
r_particle_max_draw_distance                "300000"        // Lower = less particle range, more FPS, dont go below this value it doesnt draw trooper hp bar,
r_particle_max_texture_layers               "4"             // Anything below 4 will make infernus afterburn, paige fire, and drifter's passive look very weird and blocky [def: "-1"]
//r_particle_min_timestep                     "0.00833"         
r_particle_mixed_resolution_viewstart       "800"           
r_particle_model_new8                       "1"             // Disables newer particle models. [def: "1"]
r_particle_model_per_thread_count           "40"            // I believe it is how many particle models a thread is allowed to handle.  [def: "32"]
r_particle_skip_postsim                     "1"             // Not entirely sure what it does, going off of the name I'd imagine it skips the post simulation, this is a testvar [def: "false"]
r_physics_particle_op_spawn_scale           "0"             // Prevents physics-based particle spawns.                          [def: "1"]
r_world_wind_strength                       "0"             // Disables wind effects, cosmetic only.                            [def: "40"]

// ================ Lod & Culling ================
// r_propsmaxdist                            "100"           // default: 1200
citadel_use_pvs_for_players                 "true"          // Default culls players when out of view                           [def: "false"]
// mat_viewportscale                           "1"             // Scale down the main viewport I belive this gets overwritten by video.txt [def: "1"]
phys_cull_internal_mesh_contacts            "true"          // Don't simulate the bones inside of a mesh.                       [def: "false"]
r_aoproxy_cull_dist                         "0.01"          // default: 12, might be able to do 0, idk
r_aoproxy_min_dist                          "9999"          // default: 3, 0 is always tricky so consider changing this to 1
r_aoproxy_min_dist_box                      "9999"          
r_citadel_distancefield_down_sample         "6"             // default 1
r_propsmaxdist                              "700"           
r_strip_invisible_during_sceneobject_update "1"             // Default: false
sc_aggregate_bvh_threshold                  16 //"16"            // Not fully sure what these do. Don't change them.                 [def: "128"]
sc_aggregate_indirect_draw_compaction 1
sc_aggregate_indirect_draw_compaction_threshold 16
sc_allow_dithered_lod                       "false"         // default: true
sc_clutter_density_full_size                "0.5"           
sc_clutter_density_none_size                "1"           // Default 0.0035
sc_dithered_lod_transition_amt              "0"             
sc_enable_discard                           "true"          // default true
sc_fade_distance_scale_override             "180"           // Distance objects fade in and out                                 [def: "-1"]
sc_instanced_mesh_lod_bias                  "15"            // Bias for LOD selection of instanced mesh                         [def: "1.25"]
sc_instanced_mesh_mesh_shader               "false"         // default true Toggles mesh shader rendering for instanced meshes
sc_instanced_mesh_motion_vectors            "0"             // Set 1 if you use motion blur                                     [def: "1"]
sc_instanced_mesh_opaque_fade               "false"         
sc_instanced_mesh_size_cull_bias            "10"            // Bias for size culling of instanced meshes                        [def: "1.5"]
sc_layer_batch_threshold                    128 // "16"            // Not fully sure what these do. Don't change them.                 [default: "128"]
sc_layer_batch_threshold_fullsort           "80"            // Not sure what these do. Jasper said to leave them at default     [def: "80"]
sc_max_framebuffer_copies_per_layer         "0"             // no idea what this does ngl
sc_screen_size_lod_scale_override           "0.001"         // Controls LOD scale. Lower values will have less polys            [def: "-1"]
sv_pvs_max_distance                         "8500"          // default 4000, unrender things(boxes, creeps, objs,etc) behind walls or out of viewing distance, does not affect player model.
sv_remove_ent_from_pvs                      "1"             // default 0 remove entities from potential view something, basically culling objs outside of view

// ================ Misc ================
// citadel_outer_radius_scaler               "0.25"          // I need to figure out what this does
citadel_cinematic_intro_duration_npc        "0.01"          
citadel_cinematic_intro_duration_player     "0.01"          
citadel_cinematic_intro_enabled             "-1"            
citadel_commend_toast_enemy_seconds         "0"             
citadel_commend_toast_seconds               "0"             
citadel_hideout_enable_testing_tools        "true"          // default false doesnt work
citadel_match_details_lane_stats_time       "360"           
cl_batch_entity_list_ops_during_latch       "1"             // Batch entity list adds / removes while latching interpolated variables to avoid mutex contention.    [def: "false"]
cl_interp_parallel                          "1"             // Run interpolation in parallel for entities with no children.     [def: "false"]
cl_phys_enabled                             "true"         // You can disable physics and might see an improvement in framerate, however a lot will be buggy.   [def: "true"]
cl_phys_networked_start_sleep               "true"          // try on and off, this is probably what causing result screen to pop up when idling
cl_phys_sleep_enable                        "1"             
cl_phys_timescale                           "1"             // [FPS IMPACT] 0=Disable physics (max FPS) | 1=Normal physics | Lower = slower physics, less CPU
cl_physics_highlight_active                 "0"             // Turns on the absbox for all active physics objects.  0 : un-highlight.
cl_smooth                                   "true"          // might change to false again
nav_obstruction_async_update                "true"          // Not fully sure but async good wowie                              [def: "false"]
phys_dynamic_scaling                        "true"         // default true
phys_expensive_shape_threshold              "100"           // default: 6
phys_highlight_expensive_objects_strength   "0"             // Default: 0.02 Highlight expensive physics objects strength, no need since expensive obj is disabled by default
phys_multithreading_enabled                 "1"             // default true, alr enabled no need to include ngl
cl_threaded_bvs 1
cl_threaded_client_leaf_system 1
r_async_compute_fog                         "true"          // Just whether to asyncroniously render fog                        [def: "false"]
r_citadel_depth_prepass_dynamic_objects     "false"         // Should be not prepassing entities that move                      [def: "true"]
r_drawropes                                 "0"             // Draw ropes. [def: "1"]
r_enable_rigid_animation                    "0"             
r_max_portal_render_targets                 "2"             // Maxium number of Doorman doors to allow rendering.               [def: "0"]
r_pipeline_stats_use_flush_api              "false"         
r_render_portals                            "true"          // default: true
r_renderdoc_auto_shader_pdbs                "0"             // Automatically generate shader debug info on capture.             [def: "true"]
r_ropetranslucent                           "0"             // Disables translucent rope rendering. [def: "1"]
r_translucent                               "true"          // default: true ; false gives fps but you cant see any trails, nor aoe effect, nothing
rope_collide                                "0"             // Disables rope collision simulation. [def: "1"]
rope_smooth_enlarge                         "0"             // How much to enlarge ropes in screen space for antialiasing effect. [def: "1.4"]
rope_smooth_maxalpha                        "0"             // Alpha for rope antialiasing effect. [def: "0.5"]
rope_smooth_maxalphawidth                   "0"             // Disables rope smoothing width-based alpha. [def: "1.75"]
rope_smooth_minalpha                        "0"             // Disables rope minimum smoothing alpha. [def: "0.2"]
rope_smooth_minwidth                        "0"             // Disables rope minimum smoothing width. [def: "0.3"]
rope_subdiv                                 "0"             // Sets rope subdivision (0 = minimal geometry). [def: "2"]
rope_wind_dist                              "0"             // Disables rope wind influence. [def: "1000"]
sc_disable_baked_lighting                   "true"          // default: false
sc_force_materials_batchable                "true"          // I would imagine this functions as the variable is named.         [def: "false"]
sc_hdr_enabled_override                     "0"             // default: -1
wind_system_default_resolution_xy           "0"            
wind_system_temporal_smoothing              "false"         
zipline_use_new_latch                       "0"             // Use the new latch motion for getting on a zipline. 0: Dont use 1: Just those with b_UseNewZipLineSetup 2: Everyone use. [def: "2"]

// ================ Grass ================
r_grass_end_fade                            "0"             // When to cull grass when far                                      [def: "300"]
r_grass_quality                             "0"             // Quality of the grass                                             [def: "2"]
r_grass_start_fade                          "0"             // When to cull grass when it's close I think                       [def: "0"]
r_world_wind_frequency_grass                "0"             
r_world_wind_frequency_trees                "0"             

// ================ Creep AI ================
// ai_lod_auto_enabled                       "1"             // Default 0, idk about this
ai_async_queue_max_jobs                     "1"             
ai_expression_optimization                  "1"             
ai_foot_sweep_enable                        "false"         
ai_gather_conditions_async                  "true"          // default false
ai_strong_optimizations_no_checkstand       "1"             // Not fully sure what exactly this does, but I would imagine given the name of the convar it optimizes ai. [def: "0"]
ai_think_interval                           "0.3"           
ai_think_interval_lod_low                   "1"             
ai_disable true
citadel_npc_disable_cockroaches             "true"          
citadel_npc_disable_floor_point_caching     "false"         
citadel_npc_force_animate_every_tick        "false"         // Don't change this, it does what it says on the tin.              [def: "true"]
cl_simulate_dormant_entities                "0"             // Based on the name I would imagine it does what it says.          [def: "true"]
nav_pathfind_multithread                    "1"             // default false test 1 and 0, moves npc pathing to separate thread

// ================ Audio ================
audio_enable_vmix_mastering                 "0"             // Whether the engine uses vmix to master the audio, might be a dev command [def: "true"]
dsp_slow_cpu                                "1"             
dsp_volume                                  "0"             // idk
snd_mix_async                               "1"             
snd_mixahead                                "0.01"          // Adds some latency that shouldn't be percivable to save cpu       [def: "0.001"]
snd_occlusion_bounces                       "0"             // Limits audio occlusion to save cpu                               [def: "1"]
snd_spatialize_lerp                         "0"             
snd_steamaudio_enable_perspective_correction "0"            
snd_steamaudio_num_threads                  "3"             // Audio thread count                                               [def: "4"]
snd_use_baked_occlusion                     "1"             
soundsystem_update_async                    "1"             
update_voices_low_priority                  "true"          // default false

// ================ Csm Shadows. ================
csm_cascade0_override_dist                  "0"             // All of these commands should reduce shadow quality.
csm_cascade1_override_dist                  "0"             // All of these commands should reduce shadow quality.
csm_cascade2_override_dist                  "0"             // All of these commands should reduce shadow quality.
csm_cascade3_override_dist                  "0"             // All of these commands should reduce shadow quality.
csm_max_dist_between_caster_and_receiver    "0"             // All of these commands should reduce shadow quality.
csm_max_num_cascades_override               "0"             // All of these commands should reduce shadow quality.
csm_max_shadow_dist_override                "0"             // All of these commands should reduce shadow quality.
csm_max_visible_dist                        "0"             // All of these commands should reduce shadow quality.
csm_res_override_0                          "1"             // All of these commands should reduce shadow quality.
csm_res_override_1                          "1"             // All of these commands should reduce shadow quality.
csm_res_override_2                          "1"             // All of these commands should reduce shadow quality.
csm_res_override_3                          "1"             // All of these commands should reduce shadow quality.
csm_viewmodel_shadows                       "false"         // All of these commands should reduce shadow quality.
 
        // ================ Creep AI ================
        cl_simulate_dormant_entities "false" // Based on the name I would imagine it does what it says.          [def: "true"]

        // ================ Audio ================
        audio_enable_spawn_mask_mix_layer        "false" // Disabling these should help with performance, Yay! [def: "true"]
        audio_enable_vmix_mastering              "false" // Whether the engine uses vmix to master the audio, might be a dev command [def: "true"]
        audio_viewing_damage_decay_time          "0"     // [def: "-1"]
        audio_viewing_damage_hold_time           "0"     // [def: "3"]
        snd_boxverb_simd                         "true"  // Having this be enabled should improve cpu processing of audio by a very wide margin. (THANK YOU LAUND FOR TELLING ME) [def: "true"]
        snd_diffusor_simd                        "true"  // I would assume the same is true for below. [def: "false"]
        snd_enable_subgraph_corenull_passthrough "false" // Disabling these should help with performance, Yay! [def: "true"]
        snd_mixahead                             "0.01"  // Adds some latency that shouldn't be percivable to save cpu       [def: "0.001"]
        snd_occlusion_bounces                    "0"     // Limits audio occlusion to save cpu                               [def: "1"]
        snd_occlusion_rays                       "0"     // Occlusion bounces, this effectively disables them.               [def: "4"]
        snd_soundmixer_version                   "2"     // [def: "2"]
        snd_steamaudio_num_threads               "4"     // Audio thread count                                               [def: "4"]
        snd_steamaudio_reverb_order_rendering    "0"     // The amount of directional detail in the rendered audio by Steam Audio. [def: "0"]

        // ================ Csm Shadows. ================
        // According to jasper these shouldn't do anything, but I'm keeping them because they seemed to provide a performance increase with them disabled
        // I need to do benchmarks of the config with and without these commands, however I am LAZY
        csm_cascade0_override_dist               "0"     // All of these commands should reduce shadow quality.
        csm_cascade1_override_dist               "0"     // All of these commands should reduce shadow quality.
        csm_cascade2_override_dist               "0"     // All of these commands should reduce shadow quality.
        csm_cascade3_override_dist               "0"     // All of these commands should reduce shadow quality.
        csm_max_dist_between_caster_and_receiver "0"     // All of these commands should reduce shadow quality.
        csm_max_num_cascades_override            "2"     // All of these commands should reduce shadow quality.
        csm_max_visible_dist                     "0"     // All of these commands should reduce shadow quality.
        csm_res_override_0                       "1"     // All of these commands should reduce shadow quality.
        csm_res_override_1                       "1"     // All of these commands should reduce shadow quality.
        csm_res_override_2                       "1"     // All of these commands should reduce shadow quality.
        csm_res_override_3                       "1"     // All of these commands should reduce shadow quality.
        csm_viewmodel_shadows                    "false" // All of these commands should reduce shadow quality.

        // ================ Disabling Inverse Kinematics ================
        // This segment just disables everything pertaining to inverse kinematics. As far as I can tell it doesn't produce animation artifacts and marginally improves performance
        ik_constraints_enabled            "false"
        ik_debug_dogleg3bone_enabled      "false"
        ik_debug_fabrik_backwards_enabled "false"
        ik_debug_fabrik_forwards_enabled  "false"
        ik_enable                         "true"
        ik_fabrik_backwards_enabled       "false"
        ik_fabrik_forwards_enabled        "false"
        ik_planetilt_enable               "false"
        ik_fabrik_align_chain             "0"             // Disables FABRIK chain alignment in IK (cheaper).                 [def: "1"]
        ik_final_fixup_enable             "0"             // Disables final IK fixup pass (cheaper animations, potentially less accurate). [def: "1"]

        // ================ Disabling Animgraph Stuff ================
        // Don't think these impact visuals
        anim_decode_forcewritealltransforms         "false"          // Default: false Force BatchAnimationDecode to write transformations for all bones
        anim_disable                                "true"          
        animgraph_enable_dirty_netvar_optimization   "true"  //

        animgraph_slowdownonslopes_enabled      "true"
        animgraph_footlock_calculate_tilt       "true"
        animgraph_footlock_enabled              "true"
        animgraph_footlock_ground_roll          "true"
        animgraph_footlock_hip_offset_enable    "true"
        animgraph_footlock_ik_enable            "true"
        animgraph_footlock_trace_ground_enabled "true"
        animgraph_footlock_use_hip_shift        "true"

        animgraph_enable_parallel_op_evaluation     "1"             // Allows animgraph operator evaluation to run in parallel (performance).   [def: "0"]
        animgraph_enable_parallel_preupdate         "1"             // Allows animgraph pre-update work to run in parallel (performance).       [def: "0"]


        // ================ Convars You Shouldn't/Can't Mess With But I Want to Maintain the Documentation ================
        // citadel_hud_objective_health_idle_timeout         "0"       // Causes issues with patron hp bars 
        // citadel_orb_debug_draw_state                      "-1"      // Gives a debug sphere to the soul orb in the player hideout. I like it.    [def: "-1"]
        // lb_enable_baked_shadows                           "false"   // *Disables baked shadows (game looks bright if this is on while stationary lights = 1). [def: "1"]
        // phys_dynamic_scaling                              "false"   // Makes it so that you can't shoot holiday barrels
        // ai_disable                                        "1"       // Both of these commands disable creep animations which means that neutrals and guardians won't move [def: "0"]
        // ai_disabled                                       "1"       // [def: "0"]
        // cam_idealdist                                     "0"
        // citadel_camera_dist                               "0"
        // citadel_camera_height_approach_speed              "0"       // This makes the camera go all black when set to zero. Cool!
        // citadel_camera_hero_fov                           "106"     // The field of view angle of the camera when following a hero.     [def: "90"] //
        // citadel_crosshair_hit_marker_duration             "0.00001" // Removes the hitmarker when shooting people.                      [def: "0.1"]
        // citadel_damage_text_show_effectiveness            "0"       // Shows extra “effectiveness” info in damage text (e.g., resist/weakness style feedback). As far as I can tell this is unfinished right now [def: "0"]
        // citadel_first_person                              "true"    // Puts you in first person, messes up character rendering
        // citadel_roster_select_force_enable_priority_token "true"    // Causes a crash but does what you think it would.
        // citadel_rp_show_dev_messages                      "true"    // Rich presence debug messages. Spams console with "x is doing y in the hideout"
        // citadel_weapon_spread_debug                       true      // Doesn't seem to do anything.
        // cl_input_enable_raw_keyboard                      "1"       // Surprisingly this can cause issues with holding keys after upgrading with alt. [def: "0"]
        // cl_particle_max_count                             "1500"    // Maximum allowed particles. Setting it too low will cause issues. With flooding from the console.  [def: "0"]
        // cl_particle_sim_fallback_threshold_ms             "0.3"     // Amount of simulation time that can elapse before new systems start falling back to cheaper versions [def: "6"]
        // cl_skip_update_animations                         "true"    // Setting this to  true causes models outside of the game world to a-pose. looks cute.
        // gpu_level                                         "1"       // GPU level literally doesn't matter, gets set to 2 in the engine
        // instant_replay                                    "true"    // enables/disables the replay system. If set to false players will be in the idle animation in replays [def: "true"]
        // lb_enable_envmaps                                 "false"   // This makes all characters black
        // movement_stats_debug_draw                         "true"    // Doesn't seem to do anything
        // panorama_disable_descendant_filtering             "true"    // Causes issues with the hud
        // panorama_disable_draw_fancy_quad                  "true"    // Causes issues with the hud
        // panorama_enable_secondary_layout_pass             "false"   // Setting this to false causes text (chat messages) to not wrap.
        // panorama_max_text_shadow_strength                 "10"      // Freaks out text shadows.
        // panorama_temp_comp_layer_min_dimension            "128"     // Based on the name I'm implied to believe this is the minimum size for panorama compositing, ie blur, rounded corners, etc. [def: "512"]
        // panorama_worldpanel_update_culling                "true"    // Messes with health bar rendering, the information will be inaccurate unless close to the target if set to true. It is weird.       [def: "false"]
        // phys_batch_ray_test                               "16"      // Don't know what this does? shouldn't be needed deadlock doesn't have many physics objects  [def: "0"]
        // r_citadel_gpu_culling_two_pass                    "false"   // Setting this to false will cause issues with frametime [def: "true"]
        // r_citadel_npr_force_solid_outline                 "false"   // Causes odd visual bugs with dragons and neutrals when set to true    [def: "false"]
        // r_citadel_npr_outlines                            "false"   // Enable the little black outlines on players. Unfortunately this was disabled and no longer works a few months ago.                                [def: "true"]
        // r_citadel_npr_outlines_max_dist                   "1"       // Limits outline distance to reduce unnecessary processing.        [def: "1000"]
        // r_citadel_selection_outline2_alpha                "0.2"     // Outlines on enemy players and abilities on a scale of 0-1.       [def: "0.8"]
        // r_dopixelvisibility                               "0"       // Causes issues with boxes being invisible
        // r_draw3dskybox                                    "0"       //  Enables drawing the 3D skybox layer (distant geometry).         [def: "1"]
        // r_draw_first_tri_only                             "true"    // Only draws the first triangle. Surprisingly this only supports dx11 [def: "false"]
        // r_draw_instances                                  "0"       //causes boxes to freak out on dx11
        // r_draw_overlays                                   "0"       //causes problems with the hud
        // r_drawdecals                                      "1"       // *Render decals. If not set to true lash's slam and warden's ult indicators become quite difficult to see.                                                  [def: "1"]
        // r_drawskybox                                      "true"    // Can't be changed anymore                                             [def: "true"]
        // r_drawtracers                                     "0"       // Makes lash's ground slam marker invisible. I would enable it anyway but I don't like getting fifty trillion "how do I fix this" dms
        // r_dx11_software_cmd_lists                         "0"       // causes a lot of issues
        // r_extra_render_frames                             "1"       // Setting this to anything above 0 causes issues with latency. negative values cause the game to crash. [def: "0"]
        // r_frame_sync_enable                               "false"   // Setting this to false causes vram to overflow to normal ram for some reason? Game freaks out.                [def: "true"]
        // r_opaque                                          "false"   // Causes the map to not be rendered.
        // r_showdebugoverlays                               "true"    // Shows a ton of debug overlays IT MAKES ME SO HAPPY I LOVE IT     [def: "false"]
        // r_skinning_enabled                                "false"   // makes players a pose
        // r_translucent                                     "false"   // Messes up all particles
        // r_wait_on_present                                 "true"    // Seems to cause frame rate to artificially lower
        // sc_aggregate_gpu_culling_show_culled              "true"    // Debug I think, doesn't seem to do anything                     [def: "false"]
        // sc_aggregate_render_mesh_shader                   "false"   // Using mesh shaders if available instead of drawcalls.          [def: "true"]
        // sc_aggregate_show_outside_vis                     "true"    // This makes the entire map stop rendering             [def: "false"]
        // sc_disable_procedural_layer_rendering             "false"   // Disables rendering, ie the screen is black.          [def: "false"]
        // sc_skip_traversal                                 "true"    // Disables rendering, ie the screen is black.          [def: "false"]
        // sc_throw_away_all_layers                          "true"    // Disables rendering, ie the screen is black.          [def: "false"]
        // subtick_buttons_enabled                           "true"    // Makes it so people on windows systems cannot move
        // music_hideout_debug_enabled                       "true"    // Doesn't do anything
        fog_enable               "false"
        volume_fog_enable_jitter "false" // Don't think I can

        // ====================== Commands we cannot change but I want to maintain documentation for ======================
        // ragdoll_parallel_pose_control           "1"      // Multithreaded ragdoll handling, better performance (if ragdolls aren't disabled). [def: "0"]
        // r_light_flickering_enabled              "0"      // Enables light flicker effects where used.                        [def: "1"]
        // r_decals                                "1"      // Maximum number of decals allowed. (lower = fewer bullet holes/blood/impact marks). [def: "2048"]
        // r_decals_default_fade_duration          "1"      // How quickly decals (bullet holes) fade                           [def: "3"]
        // particle_cluster_use_collision_hulls    "false"  // Should make particles able to pass through each other. Saves some perf   [def: "true"]
        // ent_joint_lines                         "false"  // [def: "true"]        // These shouldn't be needed?
        // ent_joint_names                         "false"  // [def: "true"]        //
        // particle_cluster_nodraw                 "1"      // Skips drawing particle “clusters”/grouped particle batches (performance, fewer small effects). [def: "0"]
        parallel_perform_invalidate_physics     "true"  // Not sure                                                         [def: "false"]
        citadel_npc_force_animate_every_tick "false" // Don't change this, it does what it says on the tin.              [def: "true"]
        // citadel_perf_interval_report_s          "100000" // The interval that we record performance stats to the log at measured in seconds [def: "60"]
        // citadel_hideout_enable_testing_tools    "true"   // Unfortunately this doesn't work    [def: "false"]

        // ====================== Testing Version Commands ======================
        // r_fallback_texture_lod_scale                           "8"
        // r_propsmaxdist                                         "600"

        // ================ ai_ Commands ================
        // Not certain if these actually improve performance but they aren't replicated or unable to be overwritten
        ai_async_queue_max_jobs                  "1"     //
        citadel_ai_path_pathing_time_ms_per_tick "20"    //
        ai_foot_sweep_enable                     "false" //
        ai_gather_conditions_async               "true"  //
        ai_lod_auto_enabled                      "true"  //
        ai_strong_optimizations_no_checkstand    "1"     //
        ai_think_interval                        "0.3"   //
        ai_think_interval_lod_low                "1"     //
        ai_think_interval_lod_med                "0.4"   //
        ai_think_interval_lod_very_low           "2"     //
        ai_use_async_ragdoll_fixup               "true"  //
        ai_motor_max_state_time_active           "0"     //

        // ================ citadel_ Commands ================
        citadel_action_refresh_interval           "0.11"  //
        citadel_damage_indicator_height           "10"    //
        citadel_damage_indicator_radius           "1"     //
        citadel_damage_indicator_width            "10"    //
        citadel_enable_new_ping_particle          "true"  //
        citadel_fibonnaci_sphere_trace_los_max    "80"    //
        citadel_minimap_overlap_scan_distance     "0"     //
        citadel_player_outline_enemies            "false" //
        citadel_portrait_unit_ag2_enable          "false" //
        citadel_use_pvs_for_players               "true"  //

        // ================ cl_ Commands ================
        cl_bone_cache_optimization    "1"     //
        cl_phys_animated_hierarchy    "false" //
        cl_phys_networked_start_sleep "true"  //
        cl_phys_sleep_enable          "true"  //
        cl_ragdoll_default_scale      "0"     //

        // ================ lb_ Commands ================
        lb_allow_time_sliced_shadow_map_rendering              "false" //
        lb_bin_slices                                          "0"     //
        lb_csm_cross_fade_override                             "0"     //
        lb_csm_distance_fade_override                          "0"     //
        lb_csm_receiver_plane_depth_bias                       "0"     //
        lb_csm_receiver_plane_depth_bias_transmissive_backface "0"     //
        lb_cubemap_normalization_roughness_begin               "0.01"  //
        lb_dynamic_shadow_penumbra                             "false" //
        lb_dynamic_shadow_resolution_quantization              "8"     //
        lb_enable_fog_mixed_shadows                            "false" //
        lb_enable_lights                                       "0"     //
        lb_enable_newsum                                       "false" //
        lb_max_visible_barn_lights_override                    "1"     //
        lb_mixed_shadows                                       "false" //
        lb_precomputed_shadowmap_enable                        "false" //
        lb_shadow_map_cull_empty_mixed                         "true"  //
        lb_shadow_texture_height_override                      "16"    //
        lb_shadow_texture_width_override                       "16"    //

        // ================ r_ Commands ================
        r_aoproxy_cull_dist                  "0.01"  // [def: ""]
        r_arealights                         "false" // [def: ""]
        r_citadel_fsr_enable_mip_bias        "false" // [def: ""]
        r_citadel_shadowdb                   "8"     // [def: ""]
        r_citadel_ssao_denoise_passes        "0"     // [def: ""]
        r_citadel_ssao_radius                "0"     // [def: ""]
        r_enable_cubemap_fog                 "false" // [def: ""]
        r_enable_gradient_fog                "false" // [def: ""]
        r_enable_volume_fog                  "false" // [def: ""]
        r_hair_shadowtile                    "false" // [def: ""]
        r_late_particle_job_sync             "1"     // [def: ""]
        r_ssao_blur                          "false" // [def: "true"]
        r_texture_budget_dynamic             "1"     // [def: ""]
        r_texture_lod_scale                  "8"     // Scale factor for requested texture size (texture streaming) [def: "1"]
        r_texture_nonstreaming_load          "1"     // [def: ""]
        r_texture_pool_reduce_rate           "512"   // [def: ""]
        r_texture_pool_size                  "256"   // [def: ""]
        r_texture_stream_max_resolution      "128"   // [def: ""]
        r_texture_stream_resolution_bias     "0.01"  // [def: ""]

        // ================ rope_ Commands ================
        // Deadlock doesn't use ropes (outside of lash ult I think) so this is just shutting them off to make sure)
        rope_smooth_enlarge       "0" //
        rope_smooth_maxalpha      "0" //
        rope_smooth_maxalphawidth "0" //
        rope_smooth_minalpha      "0" //
        rope_smooth_minwidth      "0" //
        rope_subdiv               "0" //

        // ================ sc_ Commands ================
        sc_aggregate_gpu_vis_culling          "true"  //
        sc_cache_envmap_lpv_lookup            "true"  //
        sc_disable_spotlight_shadows          "1"     //
        sc_dithered_lod_transition_amt        "0"     //
        sc_hdr_enabled_override               "0"     //
        sc_instanced_mesh_enable              "false" //
        sc_instanced_mesh_gpu_density_culling "false" //
        sc_max_framebuffer_copies_per_layer   "0"     //

        // ================ Misc Testing Commands ================
        citadel_hud_unit_indicators_v2_show_distance "true"  //
        con_enable                                   "true"  //
        dsd_slow_cpu                                 "1"     //
        dsp_volume                                   "0"     //
        mat_tonemap_bloom_scale                      "0"     //
        minimap_update_rate_hz                       "10"    //
        nav_obstruction_async_update                 "true"  //
        panorama_transition_time_factor              "2"     //
        snd_steamaudio_ir_duration                   "1.0"   //
        snd_steamaudio_reverb_update_rate            "10"    //
        snd_use_baked_occlusion                      "1"     //
        sparseshadowtree_disable_add_layers          "false" //
        steam_inputhandler_enabled                   "false" //
        sv_hide_ent_in_pvs                           "1"     //
        sv_remove_ent_from_pvs                       "1"     //
        sv_waterdist                                 "0"     //
        tv_enable_delta_frames                       "false" //
        update_voices_low_priority                   "true"  //
        vis_sunlight_enable                          "false" //

//  Major thanks to all of these individuals from the bottom of my heart. They are all lovely.
//- Sqooky:             I am the primary developer and maintainer of the project, but without everyone else here this project would not be maintained to this degree
//- JasperP:            My personal hero.  
//- Artemon121:         Made the Citadel cvar unhider, which helped Abdalla fetch cvars and test in-game.  
//- Boot:               Provided the csm cvars which had a notable performance improvement.  
//- Brullee:            Removed fake cvars, redundant commands, added cvarlist.md, and reformatted config  
//- Dacooder:           Made a wonderful video highlighting me and the config.  
//- Kaizuchaneru:       While not directly invovled in the deveopment, they tested most cvars  
//- Kin:                Did an insane amount of benchmarking unprompted.  
//- Maihdenless:        Started the original OptimisationLock & its Discord.  
//- Piggy:              Let me mirror his config.  
//- Soulx:              Gave me five dollars and told me about spirolactone (fucking sick I love you)
//- Tamara Mochaccina:  Contributed vindicta scope fix and the fog fix.  

// Cool people I've met because of this project who I want to thank anyway
//- 6Daves
//- Anartoast
//- Boot
//- GoreDaughter
//- Jaden
//- Jasper
//- Jb
//- Kin
//- Krisha
//- Masteroms
//- PeachCebo
//- Tamara Mochaccina
//- And you, thank you for using this and making my day <3. Please take care of yourselves.
// --------------------------------- END OF CONFIG OptimizationLock -- ver. 2 ------------------------------- \\

		"rate"
		{
			"min"		"98304"
			"default"	"786432"
			"max"		"1000000"
		}
		"sv_minrate"	"98304"
		"sv_maxunlag"	"0.500"
		"sv_maxunlag_player" "0.200"
		"sv_lagcomp_filterbyviewangle" "false"

		// Spew warning when adding/removing classes to/from the top of the hierarchy
		"panorama_classes_perf_warning_threshold_ms" "0.75"

		// Panorama - enable minidumps on JS exceptions
		"panorama_js_minidumps" "1"
		// Enable the render target cache optimization.
		"panorama_disable_render_target_cache" "0"

		// Enable the composition layer optimization
		"panorama_skip_composition_layer_content_paint" "1"

		// too expensive (500MB+) to load this
		"snd_steamaudio_load_reverb_data" "0"
		"snd_steamaudio_load_pathing_data" "0"

		// Steam Audio project specific convars
		"snd_steamaudio_enable_custom_hrtf"		"0"
		"snd_steamaudio_active_hrtf"			"0"
		"snd_steamaudio_reverb_update_rate"		"10.0"
		"snd_steamaudio_ir_duration"			"1.0"
		"snd_steamaudio_enable_pathing"			"0"
		"snd_steamaudio_invalid_path_length"	"0.0"
		"cl_disconnect_soundevent"				"citadel.convar.stop_all_game_layer_soundevents"
		"snd_event_browser_default_stack"		"citadel_default_3d"

        "snd_steamaudio_load_occlusion_data"	"0"
        "snd_steamaudio_load_dimensions_data"	"1"
        "snd_steamaudio_load_materials_data"	"0"
        "snd_steamaudio_pathing_order"				"3"
        "snd_steamaudio_pathing_order_rendering"	"3"
        "snd_steamaudio_enable_reverb"				"0"
        "snd_steamaudio_reverb_level_db"			"-6"
        "snd_steamaudio_max_probes_customdata_dimensions"	"100000"
        "snd_steamaudio_dimensions_grid_height_max"			"100"
        "snd_steamaudio_baked_dimensions_probelookup_usealternate"	"1"
        "snd_steamaudio_custombake_dimensions_size_and_inout_bake_enabled" "1"
        "snd_steamaudio_custombake_dimensions_outsidefield_bake_enabled" "0"
        "snd_steamaudio_custombake_dimensions_smallsizefield_bake_enabled" "0"
        "snd_steamaudio_dimensions_max_ray_length"			"2500"
//
//

		// voip
		"voice_in_process"			            "1"

		// Sound debugging
		"snd_report_audio_nan" "1"

		// Audio system settings
		"snd_sos_max_event_base_depth" "10"
		"sos_use_guid_filter" "1"

		"voice_always_sample_mic"
		{
			"version"	"2"
			"default"	"0"
		}

		"reset_voice_on_input_stallout"         "0"
		"voice_input_stallout"                  "0.5"
		"cl_usesocketsforloopback" "1"
		"cl_poll_network_early" "0" // default 0

		// Perf/Parallelism
		"iv_parallel_restore" "1" // EDITED BY BOOT

		// For perf reasons, since we don't use source-based DSP:
		"disable_source_soundscape_trace"       "1"

		// Networking - Induced latency (pred offset)
		"cl_tickpacket_recvmargin_desired" "5" 					// 5 ms base, min. floor for protecting against thrashing the queue
		"cl_tickpacket_desired_queuelength" "1"					// 0 = attempt to always reach the queue's min floor
		"cl_async_usercmd_send_disabled_recvmargin_min" "0.5"	// Additional frame since we do not use the async usercmd send (potentially unneccessary)
		"cl_clock_buffer_ticks"	"1"
		"cl_interp_ratio" "0"
		cl_async_usercmd_send "false"


		"fps_max"		"0"
		"fps_max_ui"	"120"

		"in_button_double_press_window" "0.3"

		// Convars that control spatialization of UI audio.
		"snd_ui_positional"								"1"
		"snd_ui_spatialization_spread"					"2.4"

		// sound volume rate change limiting
		"snd_envelope_rate"								"100.0"
		"snd_soundmixer_update_maximum_frame_rate" 		"0"

		//don't let people mess with speaker config settings.
		"speaker_config"
		{
			"min"		"0"
			"default"	"0"
			"max"		"2"
		}

		"cq_buffer_bloat_msecs_max" "120"

		"snd_soundmixer"						"Default_Mix"
		"cloth_filter_transform_stateless" "0"

		"cl_joystick_enabled" "0"
		"panorama_joystick_enabled" "0"

		"snd_event_browser_focus_events" "true"

		"cl_max_particle_pvs_aabb_edge_length" "100"

		// Allow aggregation of particles (for perf)
		"cl_aggregate_particles" "true"

		"citadel_enable_vdata_sound_preload" "true"

		"r_particle_allowprerender" "true"


		"r_add_views_in_pre_output"		"1"


		"update_all_keyframed_in_spatial_partition_update"	"0"
		"parallel_update_surrounding_bounds_in_spatial_partition_update"	"1"
		"always_perform_full_spatial_partition_update" "1"

		"cl_updaterate" "128"
		"sv_parallel_checktransmit" "2"
		"net_gather_child_fields_only" "1"
	}

	Memory
	{
		"EstimatedMaxCPUMemUsageMB"	"1"
		"EstimatedMinGPUMemUsageMB"	"1"

		"ShowInsufficientPageFileMessageBox" "1"
		"ShowLowAvailableVirtualMemoryMessageBox" "1"
	}
}
