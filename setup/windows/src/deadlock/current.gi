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

	PGIVersion "48C04ECAFC6448F8D3F41F0AA3A15D065501751CF45FBE32DF6CB951BC4F7F6E"

	Localize
	{
		DuplicateTokensAssert	1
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
		SearchPaths
		{
			Game		citadel/grimoire
			Game		citadel/addons
			Game_UILanguage		citadel_*LANGUAGE*

			Game_LowViolence	citadel_lv

			Mod				citadel
			Write				citadel
			Game				citadel
			Game				core
			Mod		core
			Write		core
		}

		"UserSettingsPathID"		"USRLOCAL"
		"LegacyUserSettingsPathID"	"MOD"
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
			game ShadowSilhouette

			dev ToolsVis
			dev ToolsWireframe

			tools ToolsUtil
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
			FakeLag			40
			FakeLoss		.1
			//FakeReorderPct 0.05
			//FakeReorderDelay 10
			//FakeJitter "low"
			FakeReorderPct 0
			FakeReorderDelay 0
			FakeJitter "off"
		}

		"SkipRedundantChangeCallbacks"	"1"
	}

	RenderSystem
	{
		IndexBufferPoolSizeMB 32
		UseReverseDepth 1
		Use32BitDepthBuffer 0
		Use32BitDepthBufferWithoutStencil 0
		VulkanMutableSwapchain 1
		"LowLatency"								"1"
		"VulkanRequireSubgroupWaveOpSupport"		"1"
		"VulkanRequireDescriptorIndexing"			"1"
		"VulkanStagingPMBSizeLimitMB" "384"
		"VulkanOnlyTestProbability" "0"
		"VulkanDefrag"				"1"
		"MinStreamingPoolSizeMB"	"1024"
		"MinStreamingPoolSizeMBTools" "2048"
	}

	NVNGX
	{
		AppID 103371621
		SupportsDLSS 1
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
		"ToolsDir"	"../sdktools"
	}

	pulse
	{
		"pulse_enabled"					"1"
	}

	Hammer
	{
		"fgd"					"citadel.fgd"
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
		"ShadowAtlasWidth" "16384"
		"ShadowAtlasHeight" "16384"
		"TimeSlicedShadowMapRendering" "1"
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
		"forcevtxfileupconvert" 1
	}

	WorldRenderer
	{
		EnvironmentMaps					1
		EnvironmentMapFaceSize			256
		EnvironmentMapRenderSize		1024
		EnvironmentMapFormat			BC6H
		EnvironmentMapPreviewFormat 		BC6H
		EnvironmentMapColorSpace		linear
		EnvironmentMapMipProcessor		GGXCubeMapBlur
		"EnvironmentMapUseCubeArray" 	1
		"EnvironmentMapCacheSizeTools"  300
		BindlessSceneObjectDesc			CitadelBindlessDesc
		GrassCastsShadows				1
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
		"features"					"modelconfig;gamepreview;wireframe_backfaces;distancefield"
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
////////////////////////////////////////////////////////////////////////////////////////////////
// Added from sqooky max fps
////////////////////////////////////////////////////////////////////////////////////////////////
	ai_async_queue_max_jobs "1"
	ai_foot_sweep_enable "false"
	ai_gather_conditions_async "true"
	ai_lod_auto_enabled "true"
	ai_motor_max_state_time_active "0"
	ai_strong_optimizations_no_checkstand "1"
	ai_think_interval "0.3"
	ai_think_interval_lod_low "1"
	ai_think_interval_lod_med "0.4"
	ai_think_interval_lod_very_low "2"
	ai_use_async_ragdoll_fixup "true"
	animgraph_enable_dirty_netvar_optimization "true"
	audio_enable_spawn_mask_mix_layer "false"
	audio_enable_vmix_mastering "false"
	cam_idealdelta "0"
	cam_ideallag "0"
	citadel_ai_path_pathing_time_ms_per_tick "20"
	citadel_camera_height_ceiling_distance "0"
	citadel_camera_soft_collision_angle "75"
	citadel_damage_report_enable "1"
	citadel_damage_text_batching_window_ability "1000"
	citadel_distance_mouse_move_for_minimap_drawing "1"
	citadel_enable_new_ping_particle "true"
	citadel_hideout_ball_show_juggle_count "1"
	citadel_hideout_ball_show_juggle_fx "1"
	citadel_hud_objective_health_debug_show_midboss "false"
	citadel_hud_objective_health_enabled "2"
	citadel_hud_unit_indicators_v2_show_distance "true"
	citadel_in_world_item_panel_dpi "0"
	citadel_minimap_overlap_scan_distance "0"
	citadel_minimap_trooper_size "2"
	citadel_per_weapon_per_surface_impact_effects "false"
	citadel_player_outline_enemies "false"
	citadel_portrait_unit_ag2_enable "false"
	citadel_show_minimap_reveal_indicators "true"
	citadel_show_old_neutral_camp_icons "false"
	citadel_show_survey "true"
	citadel_stuck_camera_trace_extra_length "0"
	citadel_test_ranked_summary "true"
	citadel_tightcamera_alternative "1"
	citadel_unit_status_allies_see_thru_walls "true"
	citadel_unit_status_hide_names "true"
	citadel_unit_status_old_update_rate "15"
	citadel_unit_status_single_bar_mode "false"
	citadel_unit_status_stamina_low_pips "7"
	cl_bone_cache_optimization "1"
	cl_fasttempentcollision "1000"
	cl_phys_animated_hierarchy "false"
	cl_phys_assume_fixed_tick_interval "true"
	cl_phys_enabled "true"
	cl_phys_networked_start_sleep "true"
	cl_phys_sleep_enable "true"
	closecaption "false"
	csm_cascade0_override_dist "0"
	csm_cascade1_override_dist "0"
	csm_cascade2_override_dist "0"
	csm_cascade3_override_dist "0"
	csm_max_dist_between_caster_and_receiver "0"
	csm_res_override_0 "1"
	csm_res_override_1 "1"
	csm_res_override_2 "1"
	csm_res_override_3 "1"
	csm_viewmodel_nearz "512"
	csm_viewmodel_shadows "false"
	debug_draw_enable "true"
	// dsd_slow_cpu "1"
	dsp_volume "0"
	engine_accurate_input_processing_delta_time "true"
	ik_fabrik_align_chain "1"
	lb_allow_time_sliced_shadow_map_rendering "false"
	lb_bin_slices "0"
	lb_csm_override_staticgeo_cascades "true"
	lb_csm_override_staticgeo_cascades_value "true"
	lb_csm_receiver_plane_depth_bias "0"
	lb_csm_receiver_plane_depth_bias_transmissive_backface "0"
	mat_colorcorrection "1"
	minimap_update_rate_hz "10"
	nav_edit_use_camera "0"
	nav_obstruction_async_update "true"
	panorama_transition_time_factor "2"
	r_async_compute_fog "true"
	r_citadel_glow_health_bar_debug "false"
	r_citadel_gpu_culling "true"
	r_citadel_shadowdb "8"
	r_citadel_ssao_denoise_passes "0"
	r_citadel_ssao_radius "0"
	r_draw_particle_children_with_parents "1"
	r_drawtracers_firstperson "false"
	r_enable_rigid_animation "false"
	r_late_particle_job_sync "1"
	r_lightmap_bicubic_filtering "1"
	r_limit_particle_job_duration "true"
	r_max_portal_render_targets "2"
	r_particle_allowprerender "true"
	r_particle_explicit_fetch "false"
	r_particle_model_new "false"
	r_particle_model_new8 "false"
	r_particle_model_per_thread_count "64"
	r_pixelvisibility_partial "false"
	r_ssao_strength "0"
	r_texture_budget_dynamic "1"
	r_texture_nonstreaming_load "1"
	r_texture_pool_reduce_rate "512"
	r_texture_stream_mip_bias "3"
	r_texture_stream_resolution_bias "0.01"
	r_vma_defrag_algorithm "0"
	rope_smooth_enlarge "0"
	rope_smooth_maxalpha "0"
	rope_smooth_maxalphawidth "0"
	rope_smooth_minalpha "0"
	rope_smooth_minwidth "0"
	rope_subdiv "0"
	rtx_dynamic_blas "false"
	rtx_dynamic_blas_caching "true"
	rtx_force_default_hitgroup "true"
	rtx_texture_resolution "64"
	sc_aggregate_bvh_threshold "256"
	sc_aggregate_gpu_vis_culling "true"
	sc_cache_envmap_lpv_lookup "true"
	sc_dithered_lod_transition_amt "0"
	sc_hdr_enabled_override "0"
	sc_instanced_mesh_enable "false"
	sc_instanced_mesh_gpu_density_culling "false"
	sc_layer_batch_threshold "256"
	snd_boxverb_simd "true"
	snd_diffusor_simd "true"
	snd_enable_subgraph_corenull_passthrough "false"
	snd_soundmixer_version "2"
	snd_steamaudio_ir_duration "1.0"
	snd_steamaudio_max_occlusion_samples "32"
	snd_steamaudio_num_diffuse_samples "512"
	snd_steamaudio_num_threads "4"
	snd_steamaudio_reverb_order_rendering "0"
	snd_steamaudio_reverb_update_rate "10"
	steam_inputhandler_enabled "true"
	// sv_hide_ent_in_pvs "1"
	// sv_remove_ent_from_pvs "1"
	tv_enable_delta_frames "false"
	update_voices_low_priority "true"
	violence_ablood "0"
////////////////////////////////////////////////////////////////////////////////////////////////
		// CompLock Pack Builder
		// "citadel_damage_text_batching_window_individual" "2"
		"citadel_unit_status_healthbar_highlight_speed" "100"
		// "citadel_unit_status_breakpoint_line_small_amt" "1000000"

		// ---- Ragdolls, physics and cloth ---------------------------------------------------------------------
		// Ragdolls stay on, the game's default: the line that turns them off is commented out (the Pack Builder's
		// ragdolls option uncomments it). Breakable props break without spawning pieces. Cloth simulation stays on
		// (the Pack Builder's cloth option changes it).
		"props_break_max_pieces_perframe" "0"

		// ---- Animation: inverse kinematics and foot locking off ----------------------------------------------
		// Inverse kinematics makes feet and hands adapt to slopes, steps and targets; foot locking keeps planted feet
		// from sliding. Both are skipped, along with the slow-down on slopes, facial morphs and morph normal
		// smoothing. Bones are computed for a model's current level of detail only.
        "ik_enable" "true"
		"ik_final_fixup_enable" 1
		"ik_constraints_enabled" "true"
        "ik_planetilt_enable" "true"

        "ik_fabrik_backwards_enabled" "false"
        "ik_fabrik_forwards_enabled" "false"

		"ik_debug_dogleg3bone_enabled" "false"
		"ik_debug_fabrik_backwards_enabled" "false"
		"ik_debug_fabrik_forwards_enabled" "false"

		"animgraph_footlock_calculate_tilt" "true"
		"animgraph_footlock_enabled" "true"
		"animgraph_footlock_ground_roll" "true"
		"animgraph_footlock_hip_offset_enable" "true"
		"animgraph_footlock_ik_enable" "true"
		"animgraph_footlock_trace_ground_enabled" "true"
		"animgraph_footlock_use_hip_shift" "true"

		"animgraph_slowdownonslopes_enabled" "true"

		"r_morphing_enabled" "false"
		"r_smooth_morph_normals" "0"
		"skeleton_instance_lod_optimization" "true"

		// ---- View distance and camera ------------------------------------------------------------------------
		// Far clip distance and map extents (nothing past them is drawn), the aspect ratio override (it sets the field
		// of view; the Pack Builder's slider writes it), then the hero camera: no wobble, no soft wall collision,
		// how far overhead health bars show, and models in front of the camera fading out fully. The view model
		// lines are for a first-person model Deadlock doesn't draw.
		citadel_camera_wobble_disable true // disable camera wobble
		citadel_camera_use_vmdl_flatten_horizontal false
		citadel_camera_use_vmdl_flatten_vertical false
		"r_citadel_clip_sphere_min_opacity" "0"
		"citadel_camera_height" "0"
		"citadel_camera_listening_offset" "-1"
		"citadel_camera_pitch_default" "0"
		"citadel_camera_see_distance_max" "7000"

		// NOTE: These line make it zoomed in
		// "citadel_camera_soft_collision" "1"
		// "citadel_camera_soft_collision_multi_thread" "0"

		"rpg_camera_yaw" "0"
		"default_fov" "0"
		"viewmodel_fov" "0"
		"r_drawviewmodel" "false"

		// ---- World detail: textures, decals, grass, clutter, wind, ropes and hair ----------------------------
		// Texture memory budget and bilinear filtering, low-resolution character decals, and the decoration turned
		// off or down: grass, ground clutter, wind on grass and trees, decorative ropes and cables (zip lines aren't
		// affected) and hair. Also the 3D skybox on monitor screens and motion vectors for instanced meshes.
		"r_texture_budget_threshold" "0.7"
		"r_texture_budget_update_period" "0.5"
		"r_texturefilteringquality" "0"
		"r_character_decal_resolution" "4"
		"sc_clutter_enable" "false"
		"r_world_wind_strength" "0"
		"r_drawropes" "false"
		"r_render_hair" "false"
		"r_grass_end_fade" "0"
		"r_grass_quality" "0"
		"r_grass_start_fade" "0"
		"r_character_decal_monitor_render_res" "64"
		"r_hair_indirect_transmittance" "false"
		"r_haircull_percent" "100"
		"r_monitor_3dskybox" "0"
		"r_ropetranslucent" "false"
		"r_world_wind_frequency_grass" "0"
		"r_world_wind_frequency_trees" "0"
		"rope_collide" "0"
		"rope_wind_dist" "0"
		"sc_clutter_density_full_size" "0.5"
		"sc_clutter_density_none_size" "1"
		"wind_system_default_resolution_xy" "0"
		"wind_system_temporal_smoothing" "false"
		"sc_instanced_mesh_motion_vectors" "0"



		// ---- HUD and UI --------------------------------------------------------------------------------------
		// The UI's layer cache (every unchanged layer stays cached, unused ones for 4 seconds), panel occlusion off
		// (HUD++'s 30 Hz repaint blinks with it on), the memory limit of the UI's script engine, damage numbers as
		// running totals, the size of the incoming-damage direction markers and how often the action prompt refreshes.
		"panorama_min_comp_layer_cache_cost" "0"
		"panorama_panel_occlusion" "0"
		"citadel_damage_text_cumulative_mode" "1"
		"panorama_comp_layer_lru_lifetime" "4"
		"v8_maximum_heap_size_mb" "1024"
		"citadel_damage_indicator_height" "10"
		"citadel_damage_indicator_radius" "1"
		"citadel_damage_indicator_width" "10"
		"citadel_action_refresh_interval" "0.11"
		"cc_captiontrace" "0"

		// ---- Entity updates ----------------------------------------------------------------------------------
		// Update handlers for nearby entities that didn't change are skipped.
		"cl_generate_postdataupdatepreserved" "false"

		// ---- Audio -------------------------------------------------------------------------------------------
		// The dynamic mix's "damage you are looking at" value has no hold and no fade.
		"audio_viewing_damage_decay_time" "0"
		"audio_viewing_damage_hold_time" "0"

//Support me at twitch.tv/kaizuchaneru
//I also have ko-fi.com/kaizuchaneru
//I spent too much time since early 2025 to give you the best possible fps without killing visual completely. if you want the lowest possible graphic, use EXTREME_LOW 

//Stuff that matters to preference:
r_aspectratio 2.5 // FOV: 1.33=70fov | 1.56=75fov | 1.75=80fov | 2.0=85fov | 2.15=90fov | 2.49=100fov | 3.0=110fov | 3.5=120fov
//Damage number disappearing too fast, comment these out
citadel_damage_text_lifetime 0.95 // damage numbers vanish instantly (default 1.5)
citadel_damage_text_lifetime_new 0.95 // Accumulated damage numbers 0.1s (default 1.5)

// VIEW DISTANCE & POP-IN  (trade FPS vs visible popping)
r_propsmaxdist 600 // Max prop draw distance (default 1200). Controls how far you see props
r_size_cull_threshold 1.6 // remove obj/boxes/candles on the ground/trooper hp/etc far away (default 0.8), I play just fine on 1.75 so don't exceed 1.75, if you have problem with soul orb not showing at your prefered distance, lower the number.
r_size_cull_threshold_shadow 1.0 // More aggressive shadow cull (default 0.2)
r_farz 4900 // Far clipping plane override (default -1 = map-controlled, then this). Lower = more FPS + more popping. Vindicta players: try 5000-7000
r_mapextents 4900 // Max map dimension for far clip (default 16384). Lower = sooner far-clip + popping. Raise if buildings pop
sc_screen_size_lod_scale_override 0.000001 // triangle sinner Force lowest LOD on everything (default -1). Biggest LOD FPS gain

//comment these outs if you want the shop portrait/ hero select/ dialogue player/ will lose FPS if you decide to do this
citadel_portrait_world_renderer_off 1 // Turn off shop portrait hero renderer (devonly, default false)
lb_enable_dynamic_lights 0 // Disable dynamic lights
lb_enable_lights 0 // Disable ALL lights
r_directlighting 0 // Disable direct lighting (cheat)
lb_max_visible_barn_lights_override 1 // Cap visible barn lights (default -1)


//Character ability decals
//r_drawdecals 0 // Don't render decals at all, uncomment if you dont want to see lash slam, warden ult black box, etc

//
//
//try not to edit the stuff below unless you know what youre doing
//everything below has been optimized for the best possible performance without sacrificing visuals.
//
//

// POST-PROCESSING
//r_postprocess_enable 0 // Disable ALL post-processing. Uncomment if not using post-processing mods like Sunlock or you want the game to look grey to gain a bit more fps
r_effects_bloom 0 // Disable bloom
r_post_bloom 0 // Disable bloom post-pass (default false — already off, reinforces)
r_bloom_tent_filter_radius 0 // Zero bloom tent-filter radius (cheat, default 0 — already off, reinforces)
r_depth_of_field 0 // Disable depth of field (default true)
r_citadel_depthoffield_enable 0 // Hard-disable DOF (default false — already off, reinforces)
r_citadel_upscaling 0 // Disable upscaling (0=off, default 4=DLSS/FSR). Keeps native res; reduces CPU post work. Uncomment if not using upscaling
//mat_colorcorrection 0 // Disable color correction. Uncomment if not using post-processing mods like Sunlock to gain a bit more fps
r_citadel_cloak_blur_amount 0 // Disable cloak/blur post-effect (cheat, default 0.01). Saves blur pass for cloaked units
//mat_colcorrection_disableentities 1 //uncomment if you want grey lookin game to gain a bit more fps


// SHADOWS
r_citadel_shadow_quality 0 // Disable shadow quality (Citadel path)
r_shadows 0 // Disable all shadow rendering (cheat)
r_citadel_shadow_caching 1 // Disable shadow caching
r_citadel_distancefield_shadows 0 // Disable distance-field soft shadows (ray-marched)
sparseshadowtree_enable_rendering 0 // (already default false — safe to reinforce)
sparseshadowtree_disable_add_layers 1 // Exclude all SST-eligible geo from shadow rendering
sparseshadowtree_disable_for_viewmodel 1 // (already default true — safe to reinforce)
lb_precomputed_shadowmap_enable 0 // Disable precomputed shadowmaps
r_citadel_gpu_preview_baked_shadows 0 // Disable baked/preview shadow denoising
r_citadel_gpu_preview_denoise 0 // Disable shadow denoiser (saves GPU passes)
r_citadel_gpu_preview_denoise_shadow_passes 0 // Zero shadow denoise passes
r_citadel_gpu_preview_denoise_passes 0 // Zero denoise passes
// CSM (kcascade ashadow izmap) tweaks — shadows disabled above, these reinforce:
lb_csm_cascade_size_override 1 // CSM cascade 1px (default -1). Shadows off anyway
lb_csm_draw_alpha_tested 0 // Don't draw alpha-tested into CSM (default true)
lb_csm_draw_translucent 0 // Don't draw translucent into CSM (default true)
lb_dynamic_shadow_resolution 0 // No dynamic shadow resolution adjustment (devonly)
lb_dynamic_shadow_resolution_base 16 // 16px base (default 1024). Shadows off anyway
lb_dynamic_shadow_penumbra 0 // Disable shadow penumbra (default true)
lb_sun_csm_size_cull_threshold_texels 100 // Cull CSM objects at 100 texels (default 10)
lb_barnlight_shadowmap_scale 0.5 // Halve barnlight shadowmap resolution (release, default 1)
lb_enable_shadow_casting 0 // Disable all stationary/dynamic shadow casting (devonly)
lb_timesliced_shadows_dynamic_size 0 // Disable timesliced shadow dynamic resizing (default true)
sc_disable_spotlight_shadows 1 // Disable spotlight shadow rendering (cheat, default false)
r_citadel_gpu_culling_shadows 1 // GPU-cull shadow views (default false). Harmless with shadows off

// FOG & ATMOSPHERICS
r_enable_volume_fog 0 // Disable volume fog
r_enable_gradient_fog 0 // Disable gradient fog
r_enable_cubemap_fog 0 // Disable cubemap fog
r_citadel_fog_quality 0 // Lowest fog quality
r_citadel_enable_pano_world_blur 0 // Disable world-blur (DOF-style haze)
fog_enable 0 // Disable fog entirely (cheat)
fog_enableskybox 0 // Disable skybox fog (cheat)
volume_fog_density_scale 0 // Zero volume fog density (cheat)
volume_fog_enable_jitter 0 // Disable fog jitter sampling (cheat)
volume_fog_temporal_filter 0 // Disable fog temporal filter (devonly)
volume_fog_intermediate_textures_hdr 0 // Skip HDR ziak intermediate fog textures (devonly, default true). VRAM saver; fog disabled anyway
r_citadel_distancefield_blur 0 // Disable distance-field blur (background blur)
r_drawskybox 0
r_draw3dskybox 0
r_monitor_3dskybox 0


// LIGHTING
r_multiscattering 0
r_citadel_disable_npr_lighting 1 // ~1 extra FPS but game looks terrible. Uncomment if you don't mind (devonly)
r_arealights 0 // Disable area lights
r_directional_lightmaps 0 // Disable directional lightmaps
//r_lightmap_bicubic_filtering 0 // Bilinear lightmap filtering instead of bicubic
r_lightmap_size 1 // 1px lightmap max (default 65536). Lightmaps cheap/disabled anyway
r_lightmap_size_directional_irradiance 0 // 0px directional irradiance (default -1 = use r_lightmap_size)
r_light_flickering_enabled 0 // Disable dynamic light flicker (devonly, default true)
r_rendersun 0 // Disable sun lighting (cheat)
lb_ssss_samples 1 // Disable subsurface scattering on characters (default 11 samples). Big GPU saver
mat_max_lighting_complexity 0 // Cap lighting complexity at cheapest (cheat, default 8)
//r_cubemap_normalization 0 // Skip cubemap normalization pass (devonly, default true). Minor GPU saver
r_dashboard_render_quality 0 // Lower dashboard render quality (devonly, default true)
mat_async_shader_load 1 // Async shader compile load (release, default false). Reduces shader-compile stutter
r_environment_map_roughness_range "0.01 0.01" // Fade region for envmap sampling (default "0.2 0.3"). Rougher values skip envmaps; 0.01 0.01 = basically turn off map reflections


// SSAO & AMBIENT OCCLUSION
r_ssao 0 // Disable SSAO
r_citadel_ssao_quality 0 // Lowest SSAO quality (off)
r_ssao_blur 0 // Disable SSAO blur pass
r_citadel_distancefield_ao_quality 0 // Distance-field AO off (already default 0 — reinforces)
r_citadel_ssao_thin_occluder_compensation 0 // Disable thin occluder AO compensation (default 0.5)
r_citadel_sun_shadow_slope_scale_depth_bias 0 // Zero shadow slope bias (default 3.54). Cleaner with shadows off



// DISTANCE FIELD (major GPU subsystem)
r_distancefield_enable 0 // Disable entire distance-field subsystem (default true). Major GPU saver - kills DF AO/blur/shadows
r_citadel_distancefield_farfield_enable 0 // Disable DF far-field trace pass (devonly, default true)
r_citadel_distancefield_down_sample 0 // DF downsample 0 (default 1). Reinforces DF shutoff


// PARTICLES & EFFECTS (big CPU saver)
// Particles
cl_aggregate_particles 1
r_update_particles_on_render_only_frames 1
"cl_aggregate_particles" "true"
"r_particle_batch_collections" "1"
r_particle_max_detail_level 0 // Only spawn lowest-detail particle systems (default -1)
r_particle_max_draw_distance 300000 // Reduce particle draw distance (default 1e6) oh yeah this one also cull the trooper hp bar for some reason
r_particle_max_size_cull 256 // Lower threshold before particles skip culling (default 0 = no cull)
// ---- Effects and particles ---------------------------------------------------------------------------
// Water splashes and metal sparks off, standard impact decal orientation.
"cl_show_splashes" "0"
"r_impacts_alt_orientation" "false"
"fx_drawmetalspark" "false"

r_particle_cables_render 1 // Skip rendering cable/rope particle geometry (default 0? keep 1 = render minimal)
r_particle_cables_cast_shadows 0 // Cable particles don't cast shadows (default 1)
r_particle_batch_collections 1 // Batch particle collections (devonly, default false). Fewer draw calls

r_particle_min_timestep 0.00241 // Min particle sim timestep (default 0). Throttle particle sim frequency slightly (thanks sqooky)
r_particle_skip_postsim 1 // Skip particle post-sim step (devonly, default false). CPU saver
r_physics_particle_op_spawn_scale 0 // Zero physics particle op spawn scale (devonly, default 1). Fewer physics-particle interactions
r_particle_fixedrandomseeds 1 // Use fixed random seeds for particles (devonly, default false). Deterministic = cacheable, minor CPU saver
cl_particle_fallback_base 5 // Enable fallback to cheaper particle FX under load (default 0)
cl_particle_fallback_multiplier 10 // More aggressively use cheap particle fallbacks (default 0)
cl_particle_sim_fallback_threshold_ms 1 // Lower threshold before fallback (default 6)
cl_particle_sim_fallback_base_multiplier 10 // More aggressive fallback once over threshold (default 5)
cl_particle_batch_mode 1 // Batch particle processing (default 1 — reinforces)
cl_impacteffects 0 // Disable client impact effects (bullet hit FX) (devonly)
cl_show_splashes 0 // Disable water/impact splash particles (devonly)
r_citadel_screenspace_particles_full_res 0 // Screen-space particles at half-res (default true)
particle_cluster_nodraw 1 // Don't draw particle clusters (devonly sv/cl/rep, default false). CPU saver
particle_cluster_use_collision_hulls false // Disable particle collision hulls (default true). Fewer collision checks
r_RainParticleDensity 0 // Disable rain particles (devonly, default 1)
fx_drawmetalspark 0 // Disable metal-spark effects on bullet hits (devonly, default 1)
func_break_max_pieces 0 // No breakable-prop debris pieces (sv/a/rep, default 15)
r_impacts_alt_orientation 0 // Simplify impact orientation (minor)
violence_ablood  0 // Disable alien blood particles (a, default true). CPU saver on damage events
violence_agibs 0 // Disable alien gib entities (default true)
violence_hblood 0 // Disable human blood particles
violence_hgibs 0 // Disable human gib entities


// GRASS & FOLIAGE
r_grass_quality 0 // Disable grass (0=Off)
r_grass_allow_flattening 0 // Disable grass flattening simulation
r_grass_vertex_lighting 0 // Disable per-vertex grass lighting (already default 0 — reinforces)
r_grass_start_fade 0 // Fade out grass at 0 distance (default 2000). Grass invisible
r_grass_end_fade 0 // End grass fade at 0 (default 3000). Grass invisible
sc_clutter_enable 0 // Disable scene clutter (rocks, debris, small props)
r_world_wind_strength 0 // kDisable world wind (stops grass/tree vertex animation)
r_world_wind_frequency_grass 0 // Zero grass wind animationaiz
r_world_wind_frequency_trees 0 // Zero tree wind animation


// HAIR  p sure those don't work but might aswell keep it for organization sakes
r_render_hair 0 // Don't render hair — bald models (cheat)
r_hair_ao 0 // Disable hair AO
r_hair_indirect_transmittance 0 // Disable hair indirect light transmission
r_hair_shadowtile 0 // Disable hair shadow tiling
r_hair_wind_motion_scale 0 // Zero hair wind animation
r_hair_wind_noise 0 // Disable hair wind noise
r_force_thick_hair 0 // Don't force thick hair (cheaper)


// MODEL LOD, GEOMETRY & CULLING
citadel_player_model_force_highest_lod false

skeleton_instance_lod_optimization 1 // Compute LOD mask internally (cheaper bone LOD, default false)
r_morphing_enabled 0 // Disable vertex morph targets / facial expressions (cheat)
r_smooth_morph_normals 0 // Disable smooth morph normals (cheaper)
scene_clientflex 0 // Disable client-side flex (facial) animation (default true)
cl_enable_eye_occlusion 0 // Disable eye occlusion queries (default true)
enable_boneflex 0 // Disable bone flex — skeletal vertex deformation (cl, a — works live)
cloth_sim_on_tick 0 // Disable per-tick cloth simulation (devonly)
cloth_update 0 // Disable cloth update altogether (devonly) you can use this if you use mods that remove character cloaks/coats/etc
r_strip_invisible_during_sceneobject_update 1 // Strip invisible objects during scene update (devonly, default false). CPU saver
// Instanced mesh LOD/cull (trees, rocks, props):
sc_instanced_mesh_lod_bias 3 // Force lower LOD on instanced meshes (devonly, default 1.25)
sc_instanced_mesh_size_cull_bias 3 // More aggressive size cull on instanced meshes (devonly, default 1.5)
sc_instanced_mesh_size_cull_bias_shadow 10 // Shadow size cull bias (default 2). Shadows off anyway
sc_instanced_mesh_motion_vectors 0 // Disable motion vectors for instanced meshes (devonly, default true). No TAA = no need
sc_instanced_mesh_opaque_fade 0 // Disable opaque fade for instanced meshes (devonly, default true). Removes fade passes
sc_allow_dithered_lod 0 // Disable dithered LOD transitions (devonly, default true). No dithering work
sc_fade_distance_scale_override 150 // LOD fade distance scale (cheat, default -1). Tighter fade
sc_force_materials_batchable 1 // Force materials to be batchable (cheat, default false). Fewer draw calls


// RAGDOLLS, LIGHTS & CLIENT THREADING ziak
r_citadel_disable_particle_lights 1
cl_disable_ragdolls 1 // Completely disable ragdolls (cheat, default false)
cl_ragdoll_default_scale 0 // Scale ragdoll to 0 (devonly, default 1)
cl_ragdoll_limit 0 // No client ragdolls (default 20). Dead units vanish instantly
//g_ragdoll_maxcount 0 // Max ragdoll count 0 (default 5, devonly sv/cl/rep)
g_ragdoll_important_maxcount 2 // No important ragdolls (default 2, devonly sv/cl/rep)

cl_retire_low_priority_lights 1 // Replace low-priority dlights with high-priority ones (default false)
cl_batch_entity_list_ops_during_latch 1 // Batch entity list adds/removes to avoid mutex contention (default false)
rope_collide 0 // Disable rope world collision (devonly cl, default 1). CPU saver; ropes not rendered anyway
//phys_threaded_cloth_bone_update 1 // zThreaded cloth-bone update (devonly sv/cl/rep, default false). [SV] may override iak
//phys_threaded_kinematic_bone_update 1 // Threaded kinematic bone update (devonly sv/cl/rep, default false). [SV] may override
//phys_threaded_kaiz_transform_update 1 // Threaded transform update (devonly sv/cl/rep, default false). [SV] may override
phys_cull_internal_mesh_contacts 1 // Cull internal mesh contacts (devonly rep, default false)
cl_simulate_dormant_entities 0 // Don't simulate dormant entities (default? devonly). CPU saver
cl_interp_parallel 1 // Run interpolation in parallel for entities with no children (devonly, default false)



// TEXTURE STREAMING & QUALITY
r_texture_lod_scale 4 // Bias textures to lower mips  blurrier, less VRAM (cheat)
r_fallback_texture_lod_scale 8 // Fallback geo uses 8x lower mip (default 2) (cheat)
r_texture_stream_max_resolution 1024 // Cap texture resolution at 512px (default unlimited)
r_texturefilteringquality 0 // Bilinear filtering (cheapest)
r_texture_pool_size 1024 // Halve texture pool (default 1600 MB)
r_max_texture_pool_size 2048 // Match cap
r_citadel_fsr_enable_mip_bias 0 // Disable FSR mip bias (avoids sharper mip loading, default true)
r_texture_eager_eviction 1 // Eagerly evict unused textures (lower VRAM). Uncomment to enable
v8_maximum_heap_size_mb 1024 //  
vulkan_batch_size 1000 // Larger Vulkan draw-call batches, fewer CPU submissions (devonly, default 500)


// ROPES & TRACERS
r_drawropes 0 // Don't render ropes/cables (cheat)
r_ropetranslucent 0 // Disable translucent rope rendering


// RENDERING PIPELINE
r_citadel_antialiasing 0 // Disable AA (default 1)
vis_sunlight_enable 0 // Use sky PVS instead of sunlight PVS (cheat, default true). Less PVS work
r_citadel_clip_sphere_min_opacity 0 // Zero clip-sphere opacity (cheat, default 0.4). Removes clip-sphere see-thru rendering


// FRAME RATE LIMITS & ENGINE SLEEP
engine_no_focus_sleep 0 // Don't sleep when window loses focus (default 20). Mines CPU alt-tabbed; set 10 if you prefer
engine_low_latency_sleep_after_client_tick 1 // Move low-latency sleep after client tick (release, default false). Better latency alignment


// AUDIO (reduce audio CPU) K
snd_ziak_occlusion_bounces 0 // Disable sound occlusion ray bounces (cheat)
//snd_occlusion_rays 0 // Zero sound occlusion rays (cheat)
//snd_steamaudio_load_occlusion_data 0 // Skip loading baked occlusion data we disabled (devonly, default true). Saves load time/memory
snd_diffusor_simd 1 // Enable SIMD for diffusor audio processor (devonly, default false). Minor audio CPU saver
snd_mixahead 0.025 // x-ms audio mix buffer (default 0.001). 0.001 = lowest latency but more CPU; 0.05 adds 50ms latency, saves CPU. Use 0.001 if you have a good CPU
//audio_enable_vmix_mastering 0 // Disable mastering DSP (cheat, default true). ⚠ May cause audio glitches — test before keeping


// NETWORKING (reduce prediction CPU) A
// cl_interp_hermite 0 // Disable hermite interpolation (cheaper, slightly jerkier). ⚠ User notes: test before changing
// net_skip_redundant_change_callbacks 1 // Skip redundant netvar change callbacks (devonly cl, default false). ⚠ User notes: test before changing
citadel_use_pvs_for_players 1 // Use PVS for players (devonly sv, default false). Less entity visibility work. [SV]


// PANO WORLD / UI  (menu/overlay render cost) I
panorama_disable_blur 1 // Disable UI blur (devonly, default false). Removes blur GPU passes in menus
panorama_disable_box_shadow 1 // Disable UI box shadows (devonly, default false)
panorama_max_fps 30 // Cap Panorama menu FPS at 30 (devonly, default 120). CPU save in menus
panorama_max_overlay_fps 30 // Cap overlay UI FPS at 30 (devonly, default 60)
//panorama_worldpanel_update_culling 1 // Cull updates for off-screen in-world UI panels (devonly cl, default false) could help with perf, need test


// MISC QUALITY KNOBS  (glow, HUD, damage numbers) Z
citadel_video_preset 0 // Lowest video preset (default 3)
// mem_level 1 // Low memory level (default 2)
//r_citadel_npr_outlines 0918 // Disable NPR cartoon character outlines (cheat)
// r_citadel_glow_health_bars 0 // Disable glow health bars. ⚠ Makes health bars invisible through walls — gameplay readability hit
citadel_boss_glow_disabled 1 // Disable boss glow (release, default false)
citadel_trooper_glow_disabled true // Disable enemy trooper glow (release, default false)
// Trooper outline and glow on; glow on guardians, walkers and the patron off.
"citadel_trooper_outline_enabled" "1"
//citadel_in_world_item_panel_dpi 0.5 // In-world item panel texture scale (default 2) - 4x less VRAM
citadel_hud_objective_health_idle_timeout 0 // Hide objective health HUD immediately (default 7)
citadel_damage_offscreen_indicator_disabled 1 // (default true — reinforces) disable to see minion hp thru wall
mat_set_shader_quality 0 // Force shader quality low (devonly). ⚠ May force shader recompiles; test first
panorama_allow_transitions 0
r_citadel_npr_force_solid_outline 1

// LIGHTING EXTREME 
lb_enable_stationary_lights 0 // Disable stationary lights
lb_enable_sunlight 0 // Disable sunlight (reinforces r_rendersun 0)
lb_enable_baked_shadows 1 // Use baked shadows (lighter on rendering)
lb_enable_fog_mixed_shadows 0 // Disable fog-mixed shadows
lb_mixed_shadows 0 // Disable mixed shadows (default true)
lb_max_visible_envmaps_override -1 // Cap envmap reflections (default -1)

//old cvars that probably still works
animated_material_attributes 0
"citadel_camera_parrot_smoothing_rate" "0"
"citadel_npc_force_animate_every_tick" "0"
//citadel_visibility_queue_rate 4 //use 2
cl_globallight_shadow_mode 0
"cl_glow_brightness" "0"
"cl_smoothtime" "0.25"
"lb_cubemap_normalization_max" "1"
"lb_cubemap_normalization_roughness_begin" "0.01"
"lb_dynamic_shadow_resolution_quantization" "32"
lb_enable_newsum 0
lb_shadow_map_cull_empty_mixed 1
"mat_slopescaledepthbias_shadowmap" "0"          // Disables shadow depth bias math
"mat_depthbias_shadowmap" "0"                    // Disables shadow depth bias math
"mat_tonemap_bloom_scale" "0"
//panorama_disable_descendant_filtering 1
"r_aoproxy_cull_dist" "0.01"
//"r_citadel_depth_prepass_cull_threshold" "0"
r_citadel_depth_prepass_dynamic_objects 0
//sc_force_single_display_list_per_layer 1
"lb_shadow_texture_width_override" "16"          // Shrinks the global shadow atlas to 16 pixels
"lb_shadow_texture_height_override" "16"         // Shrinks the global shadow atlas to 16 pixels
//lb_enable_binning 0

// r_frame_sync_enable 0

panorama_comp_layer_lru_lifetime 4       // default 1 — keeps cached composition layers alive so re-open reuses them
panorama_render_target_cache_max_size 134217728 // was 67108864  // 64 MB vs default 30 MB — cached UI layers survive between toggles
//citadel_distance_mouse_move_for_minimap_drawing "1"
r_nearz      "12"
r_particle_max_texture_layers 4
r_skip_precache_validation_check 1
engine_max_ticks_to_simulate 2
r_renderdoc_auto_shader_pdbs 0
citadel_bullet_shot_offset_fade_time 0
csm_viewmodel_farz 1
sparseshadowtree_leaf_precision_viewmodel 0
csm_viewmodel_max_shadow_dist 1
csm_viewmodel_max_visible_dist 1
r_particle_newinput 1
cl_globallight_freeze 1

//snd_disable_mixer_duck 1
//snd_kaizdisable_mixer_solo 1
csm_max_num_cascades_override 1 
csm_max_shadow_dist_override 1000
//snd_steamaudio_load_dimensions_data 0
//snd_steamaudio_load_materials_data 0
anim_resource_validate_on_load 0 

//r_dopixelvisibility 0 //will cause console spam
//r_pixelvisibility_partial 0 //will cause console spam

//CNS cvars

minimap_trooper_update_rate_hz 2 //(default 5) — fewer minimap updates, server-side. 


citadel_death_ragdoll_duration 0

//r_indirectlighting 0 //turns character black

csm_max_visible_dist 0 //(7500)
csm_sst_max_visible_dist 500 //(2000)
lb_csm_cross_fade_override 0 //(-1)
lb_csm_distance_fade_override 0 //(-1)
lb_cull_onscreen_bounce_light_shadows 1 //(false)

r_particle_mixed_resolution_viewstart 100


r_texture_stream_throttle_count 1 //(default 3)
r_texture_stream_throttle_amount 4 //(default 10) fewer streaming ops per frame, smaller individual hitches, slightly slower texture pop-in

r_particle_gpu_implicit_lds_cache 1 //(default false) — caches implicit particle data in GPU LDS (on-chip), fewer VRAM round-trips per particle. Try it.

r_animatable_mesh_shaders 1 //(default false, cheat) — animatable meshes via GPU shader path instead of CPU skinning. Experimental-sounding name, test in bot match, watch for deformed models.

thread_pool_option 4 

citadel_melee_shake_duration 0

citadel_melee_shake_amplitude 0

cl_modifier_value_cache_enabled 1 //experimental


        ///////////////
        r_citadel_shader_quality                     "0"     // default: "0" | Shader quality: 0 = low, 1 = medium, 2 = high (area lights, cubemaps on rough surfaces) This command was randomly re-added and is set to 2

        sc_max_framebuffer_copies_per_layer   "0"     //
        ///////////////




//Everyone's always telling you to be humble. When was the last time someone told you to be great?

///////////////////////////////////////////////////
////////from boot//////////////////////////////////
///////////////////////////////////////////////////

	ai_expression_optimization "1"
	anim_decode_forcewritealltransforms "true"
	anim_disable "true"
	animgraph_enable_parallel_op_evaluation "1"
	animgraph_enable_parallel_preupdate "1"
	battery_saver "0"
	citadel_camera_hero_fov "90"
	citadel_camera_soft_collision "0"
	citadel_cinematic_intro_duration_npc "0.01"
	citadel_cinematic_intro_duration_player "0.01"
	citadel_cinematic_intro_enabled "-1"
	citadel_commend_toast_enemy_seconds "0"
	citadel_commend_toast_seconds "0"
	citadel_crosshair_hit_marker_duration "0.01"
	citadel_damage_text_show_effectiveness "0"
	citadel_hideout_enable_testing_tools "true"
	citadel_match_details_lane_stats_time "360"
	citadel_minimap_use_canvas_for_neutrals "0"
	citadel_minimap_use_canvas_for_shop "0"
	citadel_npc_disable_cockroaches "true"
	citadel_npc_disable_floor_point_caching "false"
	citadel_player_glow_disabled "0"
	citadel_show_new_damage_feedback_numbers "0"
	citadel_trooper_friendly_glow_disabled "false"
	citadel_unit_status_delta_decay_delay "0"
	citadel_unit_status_delta_decay_rate "10"
	citadel_unit_status_use_new "0"
	cl_eye_yaw_multiplier "0"
	cl_input_enable_raw_keyboard "1"
	cl_parallel_readpacketentities "1"
	cl_parallel_readpacketentities_threshold "2"
	cl_particle_max_count "0"
	cl_phys_timescale "1"
	cl_physics_highlight_active "0"
	cl_prediction_savedata_postentitypacketreceived "1"
	cl_resend "15"
	cl_smooth "true"
	cl_smooth_draw_debug "0"
	cpu_level "1"
	dsp_slow_cpu "1"
	enable_priority_boost "1"
	gpu_level "1"
	gpu_mem_level "1"
	hud_free_cursor "0"
	lb_barnlight_shadow_use_precomputed_vis "0"
	m_rawinput "1"
	mat_colcorrection_disableentities "0"
	mat_viewportscale "1"
	mesh_calculate_curvature_smooth_pass_count "0"
	mm_idle_enabled "false"
	mm_idle_show_warning_at_s "999"
	nav_pathfind_multithread "1"
	net_async_clientconnect "1"

	panorama_async_compute_mipgen "1"
	panorama_temp_comp_layer_min_dimension "128"
	panorama_use_new_occlusion_invalidation "1"
	phys_dynamic_scaling "true"
	phys_expensive_shape_threshold "100"
	phys_highlight_expensive_objects_strength "0"
	phys_multithreading_enabled "1"
	phys_threaded_cloth_bone_update "1"
	phys_threaded_kinematic_bone_update "1"
	phys_threaded_transform_update "1"
	pred_cloth_pos_max "0"
	pred_cloth_pos_multiplier "0"
	pred_cloth_pos_strength "0"
	pred_cloth_rot_high "0"
	pred_cloth_rot_low "0"
	pred_cloth_rot_multiplier "0"
	presettle_cloth_iterations "0"
	props_break_apply_radial_forces "0"
	r_aoproxy_min_dist "9999"
	r_aoproxy_min_dist_box "9999"
	r_citadel_glow_health_bars "false"
	r_citadel_npr_outlines "true"
	r_citadel_npr_outlines_max_dist "600"
	r_citadel_selection_outline2_alpha "255"
	r_citadel_ssao_bent_normals "false"
	r_decals "1"
	r_decals_default_fade_duration "0.001"
	r_decals_default_start_fade "0.001"
	r_decals_max_on_deformables "0"
	r_decals_overlap_threshold "5"
	r_drawdecals "0"
	r_drawmodeldecals "0"
	r_drawparticles "true"
	r_drawtracers "0"
	r_flashlightbrightness "0"
	r_flashlightfar "0"
	r_flashlightshadowatten "0"
	r_fullscreen_gamma "2.2"
	r_gbuffer_disable_npr_lighting "true"
	r_light_sensitivity_mode "true"
	r_low_latency "1"
	r_muzzleflashbrightness "0.01"
	r_particle_cables_render_meshlets "0"
	r_pipeline_stats_use_flush_api "false"
	r_postprocess_enable "true"
	r_render_portals "true"
	r_translucent "true"
	ragdoll_parallel_pose_control "1"
	sc_disable_baked_lighting "true"
	sc_disable_shadow_materials "1"
	sc_enable_discard "true"
	sc_instanced_mesh_lod_bias_shadow "10"
	sc_instanced_mesh_mesh_shader "false"
	snd_mix_async "1"
	snd_occlusion_bounces "0"
	snd_spatialize_lerp "0"
	snd_steamaudio_enable_perspective_correction "0"
	snd_use_baked_occlusion "1"
	soundsystem_update_async "1"
	sparseshadowtree_parallel_generation "2"
	sv_parallel_sendsnapshot "2"
	sv_pvs_max_distance "8500"
	sv_waterdist "0"
	think_limit "10"
	thumper_use_plane_reflection "false"
	zipline_use_new_latch "0"
///////////////////////////////////////////////////
////////from boot//////////////////////////////////
///////////////////////////////////////////////////

///////////////////////////////////////////////////
////////from bigego////////////////////////////////
///////////////////////////////////////////////////
    ai_disabled "0"
    ai_force_serverside_ragdoll "1"
    ai_use_visibility_cache "1"
    animgraph2_enable_parallel_update "1"
    animgraph_draw_traces "0"
    animgraph_enable "1"
    animgraph_parallel_postdataupdate "1"
    animgraph_record_all "0"
    audio_relevance_debug_enabled "0"
    bullet_tracer_path_debug "0"
    citadel_ag2_controller_parallel_update_enabled "1"
    citadel_arrow_brightness "1"
    citadel_bot_brain_disable_attacks "0"
    citadel_bot_brain_disable_movement "0"
    citadel_breakable_prop_breakable_enabled "1"
    citadel_bullet_log_entities_hit "0"
    citadel_bullet_time_warp_decay_percent "1"
    citadel_bullet_tracer_recycling_enabled "1"
    citadel_damage_text_batching_window_individual "2"
    citadel_death_replay_enabled "0"
    citadel_fibonnaci_sphere_trace_los_max "80"
    citadel_minimap_draw_fow "0"
    citadel_minimap_show_hitboxes "0"
    citadel_minimap_use_effects "0"
    citadel_movement_debugdraw "0"
    citadel_orb_debug_draw_state "0"
    citadel_outer_radius_scaler "0.25"
    citadel_perf_interval_report_s "100000"
    citadel_player_anim_debug "0"
    citadel_player_debug_animgraph_movement "0"
    citadel_player_outline_fade_range_max "inf"
    citadel_player_outline_fade_range_min "inf"
    citadel_reduce_camera_shake "true"
    citadel_shoot_forward_offset "0"
    citadel_show_chat_wheel_angle_threshold "0"
    citadel_unit_status_allies_see_thru_walls_max_distance "40"
    citadel_unit_status_dpi "10"
    citadel_unit_status_max_distance_scale "0.6"
    citadel_unit_status_min_distance_scale "0.4"
    citadel_unit_status_use_v2 "0"
    citadel_unit_status_use_v2_for_nonplayers "0"
    citadel_use_vertical_healthbars "0"
    citadel_zipline_render_mode "0"
    cl_cmdrate "128"
    cl_entityiter_allow_world_occlusion "0"
    cl_frametime_summary_report_detailed "false"
    cl_hud_telemetry_frametime_show "0"
    cl_interp "0"
    cl_lagcompensation "1"
    cl_maxpackets "128"
    cl_modifier_parallel_gather_status_effect_updates "true"
    cl_particle_newinit "true"
    cl_pred_optimize "true"
    cl_pred_parallel_postnetwork "true"
    cl_predict "1"
    cl_predictioncopy_runs "0"
    cl_predictweapons "1"
    cl_resendinterval "2"
    cl_resendtimeout "2"
    cl_skel_constraints_enable "0"
    cl_skip_hierarchy_update_for_unchanged_entities "true"
    cq_enable "true"
    csm_bias_override_0 "1"
    csm_bias_override_1 "1"
    csm_bias_override_2 "1"
    csm_bias_override_3 "1"
    csm_cascade_viewdir_shadow_bias_scale "0.1"
    csm_sst_pushback_distance "100"
    csm_sst_shadow_focus_region_caster_headroom "8"
    csm_sst_shadow_focus_region_maxz "-1000"
    csm_sst_shadow_focus_region_minz "-2000"
    csm_sst_vertical_depth_shear_enable "false"
    engine_allow_multiple_simulates_per_frame "true"
    frame_sync_enabled "0"
    fs_async_threads "-1"
    g_debug_ragdoll_visualize "0"
    g_ragdoll_fadespeed "999"
    g_ragdoll_maxcount "1"
    imgui_debug_draw_dashboard_window "0"
    imgui_enable "0"
    imgui_enable_input "0"
    imgui_temp_enable "0"
    input_virtualization_block_mouse "1"
    iv_parallel_latch "1"
    iv_wrapped_parallel_latch "1"
    lb_csm_override_bulb_radius "0"
    lb_csm_override_staticgeo_cascades_animated_verts "false"
    lb_cull_offscreen_bounce_light_shadows "true"
    lb_dynamic_shadow_resolution_base_cmp_shadowmapsize "true"
    lb_precomputed_shadowmap_depth_bias "1"
    lb_shadow_map_culling "1"
    m_filter "0"
    m_mouseaccel1 "0"
    m_mouseaccel2 "0"
    m_mousespeed "0"
    mat_global_lighting_boost "1"
    mat_shading_complexity_max_instruction_count "1"
    mat_shading_complexity_max_register_count "1"
    mat_tonemap_boost "1.15"
    mat_tonemapping_occlusion_use_stencil "0"
    mm_prefer_solo_only "true"
    modifier_aura_debug "0"
    mp_allowspectators "0"
    mp_fadetoblack "1"
    net_maxcleartime "0.005"
    net_maxroutable "1200"
    net_splitpacket_maxrate "30000"
    panorama_box_shadow_no_comp_layer "false"
    panorama_clear_frames_on_device_restore "0"
    panorama_disable_descendant_filtering "true"
    panorama_draw_text_fast_path "1"
    panorama_draw_text_fast_path_text_shadow "1"
    panorama_hsbc_through_fast_path "1"
    panorama_script_cache_enabled "1"
    panorama_use_backbuffer_directly "1"
    phys_continuous_kinematic_update "0"
    phys_log_updaters "0"
    phys_powered_ragdoll_debug "0"
    phys_show_stats "0"
    phys_visualize_traces "0"
    r_allow_low_gpu_memory_mode "1"
    r_allow_onesweep_gpusort "1"
    r_always_render_all_windows "0"
    r_ambientboost "1"
    r_ambientfactor "12"
    r_ambientmin "0.35"
    r_aoproxy_default_ambient_strength "0"
    r_async_shader_compile_notify_frequency "999"
    r_cache_pool_allocations "1"
    r_character_decal_monitor_draw_frustum "0"
    r_character_decal_monitor_emissive "0"
    r_character_decal_renderdoc_capture "0"
    r_citadel_cloak_refract_amount "0"
    r_citadel_depth_prepass_cull_threshold "60"
    r_citadel_distancefield_max_distance "0"
    r_citadel_distancefield_occlusion_length "0"
    r_citadel_distancefield_ray_origin_bias_max "0"
    r_citadel_distancefield_ray_origin_bias_min "0"
    r_citadel_fsr2_sharpness "0"
    r_citadel_fsr_rcas_sharpness "0"
    r_citadel_gpu_culling_two_pass "1"
    r_citadel_gpu_debug_draw "0"
    r_citadel_mboit_enabled "0"
    r_citadel_render_game "1"
    r_citadel_selection_outline2_fade_pow "0"
    r_citadel_selection_outline2_offset "0"
    r_colorblindsim_rendermethod "0"
    r_cubemap_debug_colors "0"
    r_cubemap_normalization "1"
    r_debug_draw_safe_area_insets "0"
    r_debug_precipitation "0"
    r_dof_override "0"
    r_dopixelvisibility "true"
    r_draw_instances "1"
    r_drawblankworld "0"
    r_drawdevvisualizers "0"
    r_drawpixelvisibility "0"
    r_dx11_software_cmd_lists "1"
    r_experimental_lag_limiter "0"
    r_fastzreject "1"
    r_flashlightambient "0"
    r_flashlightconstant "0"
    r_flashlightfov "90"
    r_flashlightlinear "0"
    r_flashlightlockposition "0"
    r_flashlightvisualizetrace "0"
    r_flush_on_pooled_ib_resize "false"
    r_force_ambient "2"
    r_force_zprepass "0"
    r_frame_sync_enable "1"
    r_grass_alpha_test "0"
    r_grass_density_mode "0"
    r_hair_meshshader "0"
    r_impacts_decal_grazing_incidence_cutoff "0.0001"
    r_impacts_decal_grazing_incidence_variance "0.0001"
    r_indirectlighting "1"
    r_lighting_only "0"
    r_lod "-5"
    r_mipgen_compute_shader "1"
    r_mixed_shadows_fade_out_time "0.0001"
    r_opaque "1"
    r_particle_cables_culling "1"
    r_particle_enable_fastpath "1"
    r_particle_gpu_implicit "1"
    r_particle_timescale "1.1"
    r_pipeline_stats_command_flush "0"
    r_pipeline_stats_present_flush "0"
    r_pixelvisibility_spew "0"
    r_RainAllowInSplitScreen "0"
    r_removedecals "1"
    r_reset_character_decals "0"
    r_shadowtile_waveops "0"
    r_show_gpu_memory_visualizer "0"
    r_showdebugrendertarget "0"
    r_showsunshadowdebugrendertargets "0"
    r_showsunshadowdebugsplitvis "0"
    r_size_cull_threshold_fade "0"
    r_skinning_enabled "1"
    r_suppress_redundant_state_changes "1"
    r_texture_hookup_uses_threadpool "1"
    r_texture_load_async "1"
    r_texture_stream_throttle_count_over_budget "0"
    r_threaded_particle_creation "1"
    r_threaded_particles "1"
    r_threaded_scene_object_update "1"
    r_use_memory_budget_model "true"
    r_vma_defrag_enabled "1"
    r_vulkan_sw_cmd_lists "1"
    ragdoll_lru_debug_removal "0"
    run_voicecontainer_async "1"
    save_parallel "true"
    sc_aggregate_gpu_culling "true"
    sc_aggregate_gpu_occlusion_culling "1"
    sc_aggregate_render_mesh_shader "false"
    sc_aggregate_rtproxy_instanced_geo "false"
    sc_aggregate_rtproxy_unique_geo "false"
    sc_allow_dynamic_constant_batching "1"
    sc_allow_precomputed_vismembers "1"
    sc_barnlight_enable_precomputed_vis "1"
    sc_disable_culling_boxes "1"
    sc_disable_shadow_fastpath "0"
    sc_force_single_display_list_per_layer "1"
    sc_instanced_mesh_gpu_culling "true"
    sc_mesh_backface_culling "1"
    sc_mesh_gpu_occlusion_culling "true"
    sc_mesh_gpu_volume_culling "true"
    sc_mesh_shadows_batch_across_materials "false"
    sc_shadow_depth_bias "0"
    sc_shadow_depth_bias_state_override "true"
    sc_shadow_slopescale_depth_bias "0"
    shake_show "false"
    show_visibility_boxes "0"
    snd_disable_mixer_duck "1"
    snd_event_cone_debug "0"
    snd_occlusion_debug "0"
    snd_occlusion_rays "0"
    snd_sound_areas_debug "0"
    snd_steamaudio_enable_editor_profiling "0"
    snd_steamaudio_enable_occlusion_caching "1"
    snd_steamaudio_enable_ordertruncated_ambisonics_hrtf "0"
    soundscape_radius_debug "0"
    soundscape_update_include_bots "0"
    sparseshadowtree_cs_exclude_next_cascade_region "1"
    spec_replay_enable "0"
    stats_collect_gpu "0"
    // sv_cloth_interp_rot "0"
    // sv_debug_overlays_bandwidth "65536"
    // sv_enable_donttransmit "1"
    // sv_force_transmit_players "1"
    // sv_frame_perf_sample_buffer_max "100"
    // sv_maxupdaterate "40"
    // sv_minupdaterate "10"
    // sv_parallel_packentities "2"
    // sv_stepsize "18"
    vis_enable "1"
    vprof_on "0"
 
///////////////////////////////////////////////////
////////from bigego////////////////////////////////
///////////////////////////////////////////////////

///////////////////////////////////////////////////
////////from all////////////////////////////////
///////////////////////////////////////////////////

    net_culloptimization "1"
    net_skip_redundant_change_callbacks "1"

    cl_particle_budget "0"
    cl_particle_retire_cost "0.225"
    cl_particle_simulate_parallel "1"
    cl_phys_maxticks "3"
    cl_phys_props_enable "0"
    cl_phys_props_max "0"
    cl_playerspraydisable "1"
    cl_predict_after_every_createmove "0"
    cl_predictphysics "0"
    cl_ragdoll_collide "0"
    cl_SetupAllBones "0"
    cl_show_bloodspray "0"
    cl_showhelp "0"
    cl_threaded_bone_setup "0"
    cl_threaded_bvs "0"
    cl_threaded_client_leaf_system "1"


    cl_async_usercmd_send_async "1"

    ai_frametime_limit "0.0052"

    animgraph_enable_parallel_update "1"
    animgraph_footlock_auto_ledge_detection "0"
    animgraph_footlock_auto_stair_detection "0"

    r_gpu_cull "1"
    r_gpu_cull_models "1"
    r_gpu_cull_models_range "4600"

    r_occlusion "0"
    r_occlusion_culling "1"
    r_occlusionspew "0"
    r_particle_debug_filter "0"
    r_particle_depth_feathering "0"
    r_particle_lighting_enable "0"
    r_particle_low_res_render "1"
    r_particle_radius_cull "1"
    r_particle_shadows "0"
    r_particle_shadows_compute "0"
    r_particle_sim_spike_threshold_ms "10"
    r_particle_skip_update "1"
    r_particle_update_rate "2"

    shaderquality "0"

    tracer_extra "0"

    sys_minidumpspewlines "0"

    sc_aggregate_indirect_draw_compaction "1"
    // sc_aggregate_indirect_draw_compaction_threshold"16"
///////////////////////////////////////////////////
////////from all////////////////////////////////
///////////////////////////////////////////////////

        "rate"
        {
            "min"       "133120" // // before 98304
            "default"   "786432"
            "max"       "1000000"
        }

        // Networking - General
        "sv_minrate"    "133120"
        "sv_maxunlag"   "0.500"
        "sv_maxunlag_player" "0.200"
        "sv_lagcomp_filterbyviewangle" "false"
        "cl_usesocketsforloopback" "1"
        "cl_poll_network_early" "0"
        "cq_buffer_bloat_msecs_max" "120"                       // 7.68 ticks @64hz max cq bloat

        // Networking - Induced latency (pred offset)
        "cl_tickpacket_recvmargin_desired" "5"                  // 5 ms base, min. floor for protecting against thrashing the queue
        "cl_tickpacket_desired_queuelength" "1"
        "cl_async_usercmd_send_disabled_recvmargin_min" "0.5"   // Additional frame since we do not use the async usercmd send (potentially unneccessary)
        "cl_clock_buffer_ticks" "1"                             // Buffer added to the simulation clock margin ( affects pred offset and cadence of client world ticks )
        "cl_interp_ratio" "0"
        "cl_async_usercmd_send" "false"                         // We don't support early prediction at the moment, which async send requires

        // Nav gen
        "nav_gen_connect_dist_a" "2.0"

        // Spew warning when adding/removing classes to/from the top of the hierarchy
        "panorama_classes_perf_warning_threshold_ms" "0.75"

        // Panorama - enable minidumps on JS exceptions
        "panorama_js_minidumps" "1"
        // Enable the render target cache optimization.
        "panorama_disable_render_target_cache" "0"

        // Enable the composition layer optimization
        "panorama_skip_composition_layer_content_paint" "1"

        // Steam audio loading data
        "snd_steamaudio_load_reverb_data"       "0"
        "snd_steamaudio_load_pathing_data"      "0"
        "snd_steamaudio_load_occlusion_data"    "0"
        "snd_steamaudio_load_dimensions_data"   "1"
        "snd_steamaudio_load_materials_data"    "0"

        // Steam Audio project specific convars
        "snd_steamaudio_enable_custom_hrtf"         "0"
        "snd_steamaudio_active_hrtf"                "0"
        "snd_steamaudio_pathing_order"              "3"
        "snd_steamaudio_pathing_order_rendering"    "3"
        "snd_steamaudio_enable_pathing"             "0"
        "snd_steamaudio_enable_reverb"              "0"
        "snd_steamaudio_reverb_level_db"            "-6"
        "snd_steamaudio_enable_pathing"             "0"
        "snd_steamaudio_invalid_path_length"        "0.0"
        "snd_steamaudio_max_probes_customdata_dimensions"   "100000"
        "snd_steamaudio_dimensions_grid_height_max"         "100"
        "snd_steamaudio_baked_dimensions_probelookup_usealternate"  "1"
        "snd_steamaudio_custombake_dimensions_size_and_inout_bake_enabled" "1"
        "snd_steamaudio_custombake_dimensions_outsidefield_bake_enabled" "0"
        "snd_steamaudio_custombake_dimensions_smallsizefield_bake_enabled" "0"
        "snd_steamaudio_dimensions_max_ray_length"          "2500"
        "cl_disconnect_soundevent"              "citadel.convar.stop_all_game_layer_soundevents"
        "snd_event_browser_default_stack"       "citadel_default_3d"
        
        // voip
        "voice_in_process"                      "1"

        // Sound debugging
        "snd_report_audio_nan" "1"

        // Audio system settings
        "snd_sos_max_event_base_depth" "10"
        "sos_use_guid_filter" "1"

        "voice_always_sample_mic"               
        {
            "version"   "2"
            "default"   "0"
        }

        "reset_voice_on_input_stallout"         "0"
        "voice_input_stallout"                  "0.5"
        
        "audio_enclosure_calc_enabled"      "0"

        "sc_layer_batch_threshold_fullsort" "20"

        // Perf/Parallelism
        "iv_parallel_restore" "1"

        // For perf reasons, since we don't use source-based DSP:
        "disable_source_soundscape_trace"       "1"
    
        "in_button_double_press_window" "0.3"

        // Convars that control spatialization of UI audio.
        "snd_ui_positional"                             "1"
        "snd_ui_spatialization_spread"                  "2.4"
        
        // sound volume rate change limiting
        "snd_envelope_rate"                             "100.0"
        "snd_soundmixer_update_maximum_frame_rate"      "0"

        //don't let people mess with speaker config settings.
        "speaker_config"
        {
            "min"       "0"
            "default"   "0"
            "max"       "2"
        }


        "snd_soundmixer"                        "Default_Mix"
        "cloth_filter_transform_stateless" "0"

        "cl_joystick_enabled" "0"
        "panorama_joystick_enabled" "0"

        "snd_event_browser_focus_events" "true"

        "cl_max_particle_pvs_aabb_edge_length" "100"
        
        
        "citadel_enable_vdata_sound_preload" "true"

        "r_add_views_in_pre_output"     "1"

        // Disable Cubemap Brightening
        "lb_cubemap_normalization_max"      "1"

        "update_all_keyframed_in_spatial_partition_update"  "0"
        "parallel_update_surrounding_bounds_in_spatial_partition_update"    "1"
        "always_perform_full_spatial_partition_update" "1"
        "cl_interp_parallel" "1"
        "parallel_perform_invalidate_physics" "1"
        "phys_agg_world_compounds" "0"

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
