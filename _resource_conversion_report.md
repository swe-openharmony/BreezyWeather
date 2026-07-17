# Android to HarmonyOS Resource Conversion Report

_BreezyWeather (Opus 4.7 spec_to_app pipeline)_

## Summary
- Total Android resource files found: 595
- Successfully converted: 331
- Unmappable (no HarmonyOS equivalent): 230
- Failed: 0
- Resource dependencies found: 1648
- Dependencies satisfied: 1612
- Dependencies unsatisfied (real, unique): 3
- Dependencies suppressed (wildcard false-positive from raw/keep.xml): 24
- Recovered from APK: 11

## Resources Recovered from APK

| Resource | Source | HarmonyOS Target |
|---|---|---|
| @color/secondary_text_default_material_light | apk:res/color | entry\src\main\resources\base\element\color.json |
| @color/secondary_text_default_material_dark | apk:res/color | entry\src\main\resources\base\element\color.json |
| @color/material_grey_800 | apk:res/color | entry\src\main\resources\base\element\color.json |
| @dimen/design_snackbar_padding_vertical | apk:res/dimen | entry\src\main\resources\base\element\float.json |
| @dimen/design_snackbar_padding_horizontal | apk:res/dimen | entry\src\main\resources\base\element\float.json |
| @dimen/design_snackbar_extra_spacing_horizontal | apk:res/dimen | entry\src\main\resources\base\element\float.json |
| @dimen/mtrl_toolbar_default_height | apk:res/dimen | entry\src\main\resources\base\element\float.json |
| @integer/design_snackbar_text_max_lines | apk:res/integer | entry\src\main\resources\base\element\integer.json |
| @string/bottom_sheet_behavior | apk:res/string | entry\src\main\resources\base\element\string.json |
| @raw/aboutlibraries | apk:raw/aboutlibraries.json | entry\src\main\resources\rawfile\aboutlibraries.json |
| @font/robotoflex_family | apk:font/robotoflex_family.xml | entry\src\main\resources\rawfile\fonts\robotoflex_family.xml |

## Unsatisfied Dependencies (real)

| Missing Dependency | Referenced From (first 3) | Notes |
|---|---|---|
| @color/material_on_primary_emphasis_medium | main/values/styles.xml | Material theme alpha alias — handle in ArkUI directly |
| @drawable/selectable_item_background | main/layout/container_main_header.xml; main/layout/dialog_adaptive_icon.xml; main/layout/dialog_animatable_icon.xml (+7 more) | Theme attribute (?attr/selectableItemBackground) — handle in ArkUI directly |
| @drawable/selectable_item_background_borderless | main/values/styles.xml | Theme attribute (?attr/selectableItemBackground) — handle in ArkUI directly |

## Suppressed Wildcard References (raw/keep.xml ProGuard wildcards)

These are ProGuard `tools:keep="@drawable/foo_*"` wildcards (the trailing `*` is stripped by the dependency-extraction regex). They do not reference concrete resources and are intentionally suppressed.

| Pseudo-reference | First Source |
|---|---|
| @drawable/weather_clear_ | main/raw/keep.xml |
| @drawable/weather_partly_cloudy_ | main/raw/keep.xml |
| @drawable/weather_cloudy_ | main/raw/keep.xml |
| @drawable/weather_rain_ | main/raw/keep.xml |
| @drawable/weather_snow_ | main/raw/keep.xml |
| @drawable/weather_wind_ | main/raw/keep.xml |
| @drawable/weather_fog_ | main/raw/keep.xml |
| @drawable/weather_haze_ | main/raw/keep.xml |
| @drawable/weather_sleet_ | main/raw/keep.xml |
| @drawable/weather_hail_ | main/raw/keep.xml |
| @drawable/weather_thunder_ | main/raw/keep.xml |
| @drawable/weather_thunderstorm_ | main/raw/keep.xml |
| @drawable/shortcuts_clear_ | main/raw/keep.xml |
| @drawable/shortcuts_partly_cloudy_ | main/raw/keep.xml |
| @drawable/shortcuts_cloudy_ | main/raw/keep.xml |
| @drawable/shortcuts_rain_ | main/raw/keep.xml |
| @drawable/shortcuts_snow_ | main/raw/keep.xml |
| @drawable/shortcuts_wind_ | main/raw/keep.xml |
| @drawable/shortcuts_fog_ | main/raw/keep.xml |
| @drawable/shortcuts_haze_ | main/raw/keep.xml |
| @drawable/shortcuts_sleet_ | main/raw/keep.xml |
| @drawable/shortcuts_hail_ | main/raw/keep.xml |
| @drawable/shortcuts_thunder_ | main/raw/keep.xml |
| @drawable/shortcuts_thunderstorm_ | main/raw/keep.xml |

## Layout & Menu Dependency Sample (top 30)

Layouts/menus are not converted (ArkUI replaces them); these rows verify that the resources they reference will be available when the developer rebuilds the UI.

| Source | Dependencies | All Satisfied? |
|---|---|---|
| main/layout/activity_card_display_manage.xml | @style/BreezyWeatherTheme.AppBarTheme OK, @style/BreezyWeatherTheme.ToolbarTheme OK, @string/settings_main_cards_title OK, @drawable/ic_toolbar_back OK, @string/action_back OK, @id/appBar OK | Yes |
| main/layout/activity_daily_trend_display_manage.xml | @style/BreezyWeatherTheme.AppBarTheme OK, @style/BreezyWeatherTheme.ToolbarTheme OK, @string/settings_main_daily_trends_title OK, @drawable/ic_toolbar_back OK, @string/action_back OK, @id/appBar OK | Yes |
| main/layout/activity_hourly_trend_display_manage.xml | @style/BreezyWeatherTheme.AppBarTheme OK, @style/BreezyWeatherTheme.ToolbarTheme OK, @string/settings_main_hourly_trends_title OK, @drawable/ic_toolbar_back OK, @string/action_back OK, @id/appBar OK | Yes |
| main/layout/activity_preview_icon.xml | @style/BreezyWeatherTheme.AppBarTheme OK, @style/BreezyWeatherTheme.ToolbarTheme OK, @drawable/ic_toolbar_back OK, @string/action_back OK | Yes |
| main/layout/activity_widget_config.xml | @dimen/small_margin OK, @dimen/normal_margin OK, @string/widget_label_view_style OK, @style/content_text OK, @id/activity_widget_config_viewStyleTitle OK, @style/spinner_item OK, ... +24 more | Yes |
| main/layout/container_main_air_quality.xml | @style/ShapeAppearance.Material3.Corner.Full OK, @color/colorLevel_3 OK, @drawable/weather_haze_mini_xml OK, @dimen/title_text_size OK, @string/air_quality_short OK | Yes |
| main/layout/container_main_alert.xml | @color/alert_background OK, @style/ShapeAppearance.Material3.Corner.ExtraLarge OK | Yes |
| main/layout/container_main_astro.xml | @style/ShapeAppearance.Material3.Corner.ExtraLarge OK, @dimen/small_margin OK, @id/title OK, @dimen/title_text_size OK | Yes |
| main/layout/container_main_clock.xml | @drawable/clock_shape OK, @style/Weather.TextAppearance.MainBlock.Clock OK | Yes |
| main/layout/container_main_daily_trend_card.xml | @style/ShapeAppearance.Material3.Corner.ExtraLarge OK, @dimen/large_margin OK, @drawable/ic_calendar OK, @string/daily_forecast OK, @style/content_text OK, @style/Widget.Material3Expressive.MaterialButtonGroup.Connected OK, ... +2 more | Yes |
| main/layout/container_main_header.xml | @drawable/selectable_item_background MISSING, @dimen/small_margin OK, @dimen/normal_margin OK, @dimen/content_text_size OK, @drawable/ic_time OK, @style/large_title_text OK, ... +1 more | No |
| main/layout/container_main_hourly_trend_card.xml | @style/ShapeAppearance.Material3.Corner.ExtraLarge OK, @dimen/large_margin OK, @drawable/ic_schedule OK, @string/hourly_forecast OK, @style/content_text OK, @style/Widget.Material3Expressive.MaterialButtonGroup.Connected OK, ... +2 more | Yes |
| main/layout/container_main_humidity.xml | @style/ShapeAppearance.Material3.Corner.ExtraLarge OK, @drawable/ic_humidity_percentage OK, @dimen/title_text_size OK, @string/humidity OK, @style/Weather.TextAppearance.MainBlock.NumberDigit OK, @drawable/humidity_dew_point_circle OK, ... +1 more | Yes |
| main/layout/container_main_pollen.xml | @style/ShapeAppearance.Material3.Corner.ExtraLarge OK, @drawable/ic_allergy OK, @dimen/title_text_size OK, @string/pollen OK, @dimen/small_margin OK, @dimen/material_icon_size OK, ... +7 more | Yes |
| main/layout/container_main_precipitation.xml | @style/ShapeAppearance.Material3.Corner.ExtraLarge OK, @drawable/ic_precipitation OK, @dimen/title_text_size OK, @string/precipitation OK, @style/TextAppearance.Material3.DisplaySmall OK | Yes |
| main/layout/container_main_precipitation_nowcast_card.xml | @style/ShapeAppearance.Material3.Corner.ExtraLarge OK, @dimen/large_margin OK, @drawable/ic_umbrella OK, @style/content_text OK, @dimen/nowcasting_chart_height OK, @style/NowcastingChart OK | Yes |
| main/layout/container_main_pressure.xml | @style/ShapeAppearance.Material3.Corner.Full OK, @drawable/ic_gauge OK, @dimen/title_text_size OK, @string/pressure OK, @style/Weather.TextAppearance.MainBlock.NumberDigit OK | Yes |
| main/layout/container_main_uv.xml | @drawable/ic_uv OK, @dimen/title_text_size OK, @string/uv_index_short OK, @style/Weather.TextAppearance.MainBlock.NumberDigit OK | Yes |
| main/layout/container_main_visibility.xml | @style/ShapeAppearance.Material3.Corner.Full OK, @drawable/visibility_shape OK, @drawable/ic_eye OK, @string/visibility OK, @dimen/title_text_size OK, @style/Weather.TextAppearance.MainBlock.NumberDigit OK | Yes |
| main/layout/container_main_wind.xml | @style/ShapeAppearance.Material3.Corner.Full OK, @drawable/ic_wind OK, @dimen/title_text_size OK, @string/wind OK, @style/Weather.TextAppearance.MainBlock.NumberDigit OK | Yes |
| main/layout/container_snackbar_layout.xml | @style/Widget.Design.Snackbar OK | Yes |
| main/layout/container_snackbar_layout_card.xml | @style/Widget.Design.Snackbar OK | Yes |
| main/layout/container_snackbar_layout_inner.xml | @dimen/design_snackbar_padding_vertical OK, @dimen/design_snackbar_padding_horizontal OK, @style/title_text OK, @integer/design_snackbar_text_max_lines OK, @dimen/design_snackbar_extra_spacing_horizontal OK | Yes |
| main/layout/container_snackbar_layout_inner_card.xml | @dimen/small_margin OK, @style/material_card OK, @dimen/material3_card_list_item_corner_radius OK, @dimen/design_snackbar_padding_vertical OK, @dimen/design_snackbar_padding_horizontal OK, @style/title_text OK, ... +2 more | Yes |
| main/layout/dialog_adaptive_icon.xml | @drawable/selectable_item_background MISSING, @dimen/normal_margin OK, @string/settings_icon_packs_weather_adaptive_icon OK, @drawable/shortcuts_clear_day OK | No |
| main/layout/dialog_animatable_icon.xml | @drawable/selectable_item_background MISSING, @dimen/current_weather_icon_container_size OK, @dimen/normal_margin OK, @drawable/weather_clear_day OK | No |
| main/layout/dialog_minimal_icon.xml | @drawable/selectable_item_background MISSING, @dimen/material_icon_size OK, @string/settings_icon_packs_weather_icon_light OK, @drawable/weather_clear_day_mini_light OK, @string/settings_icon_packs_weather_icon_grey OK, @drawable/weather_clear_day_mini_grey OK, ... +2 more | No |
| main/layout/fragment_home.xml | @dimen/small_margin OK, @drawable/ic_list OK, @string/action_location_list OK, @string/action_pull_down_to_refresh OK, @dimen/normal_margin OK | Yes |
| main/layout/item_button.xml | @style/Widget.Material3Expressive.Button OK | Yes |
| main/layout/item_card_display.xml | @drawable/selectable_item_background MISSING, @animator/touch_raise OK, @drawable/ic_delete OK, @drawable/ic_drag OK, @string/settings_items_drag_to_sort OK, @style/material_image_button OK, ... +9 more | No |

## Converted Resource Dependency Sample (top 30)

| Source | Dependencies | All Satisfied? |
|---|---|---|
| main/animator/touch_raise.xml | @dimen/touch_rise_z OK | Yes |
| main/drawable/widget_card_dark.xml | @dimen/material3_widget_corner_radius OK | Yes |
| main/drawable/widget_card_follow_system.xml | @dimen/material3_widget_corner_radius OK, @color/colorWidgetRoot OK | Yes |
| main/drawable/widget_card_light.xml | @dimen/material3_widget_corner_radius OK | Yes |
| main/drawable/widget_m3_background.xml | @color/colorWidgetM3Root OK | Yes |
| main/drawable/widget_m3_current_background.xml | @color/colorWidgetM3Root OK | Yes |
| main/drawable/wind_arrow.xml | @color/sys_widget_background OK | Yes |
| main/drawable/wind_variable.xml | @color/sys_widget_background OK | Yes |
| main/font/robotoflex_family.xml | @font/robotoflex OK | Yes |
| main/font-v26/robotoflex_family.xml | @font/robotoflex OK | Yes |
| main/raw/keep.xml | @raw/aboutlibraries OK, @drawable/weather_clear_ WILDCARD-FALSEPOS, @drawable/weather_partly_cloudy_ WILDCARD-FALSEPOS, @drawable/weather_cloudy_ WILDCARD-FALSEPOS, @drawable/weather_rain_ WILDCARD-FALSEPOS, @drawable/weather_snow_ WILDCARD-FALSEPOS, ... +19 more | Yes |
| main/values/arrays.xml | @string/settings_follow_system OK, @string/settings_color_light OK, @string/settings_color_dark OK, @string/settings_appearance_dark_mode_locations_day_night OK, @string/settings_appearance_dark_mode_locations_dark OK, @string/settings_background_updates_refresh_never OK, ... +124 more | Yes |
| main/values/colors.xml | @color/md_theme_surfaceVariant OK, @color/md_theme_primary OK, @color/secondary_text_default_material_light OK, @color/md_theme_surface OK, @color/material_grey_800 OK, @color/md_theme_onSurface OK | Yes |
| main/values/dimens.xml | @dimen/standard_weather_icon_size OK, @dimen/large_title_text_size OK, @dimen/title_text_size OK, @dimen/subtitle_text_size OK, @dimen/content_text_size OK | Yes |
| main/values/strings.xml | @string/label_description OK, @string/chart_maximum_value OK, @string/chart_average OK, @string/about_dependencies OK, @string/settings_appearance_calendar_title OK, @string/settings_section_general OK, ... +65 more | Yes |
| main/values/styles.xml | @color/md_theme_primary OK, @color/md_theme_onPrimary OK, @color/md_theme_primaryContainer OK, @color/md_theme_onPrimaryContainer OK, @color/md_theme_secondary OK, @color/md_theme_onSecondary OK, ... +66 more | No |
| main/values/themes.xml | @color/colorWidgetM3TextPrimary OK, @color/colorWidgetM3TextSecondary OK | Yes |
| main/values-fr/strings.xml | @string/notification_channel_background_services OK | Yes |
| main/values-night/colors.xml | @color/colorTextLight2nd OK, @color/secondary_text_default_material_dark OK | Yes |
| main/values-night/styles.xml | @dimen/widget_current_weather_icon_size OK, @color/colorTextTitle OK, @dimen/widget_aa_text_size OK, @drawable/clock_hour_light OK, @drawable/clock_minute_light OK, @drawable/clock_dial_light OK | Yes |
| main/values-v26/styles.xml | @style/TextAppearance.Material3.DisplaySmall OK, @font/robotoflex_family OK | Yes |
| main/values-v28/styles.xml | @style/TextAppearance.Material3.DisplaySmall OK, @font/robotoflex_family OK | Yes |
| main/values-v29/styles.xml | @style/TextAppearance.Compat.Notification.Title OK, @dimen/large_title_text_size OK, @dimen/title_text_size OK, @style/TextAppearance.Compat.Notification.Line2 OK, @dimen/content_text_size OK, @style/TextAppearance.Compat.Notification.Time OK, ... +3 more | Yes |
| main/values-v31/themes.xml | @color/ic_launcher_background OK, @drawable/ic_launcher_foreground OK, @color/colorWidgetM3TextPrimary OK, @color/colorWidgetM3TextSecondary OK | Yes |
| main/values-xhdpi/dimens.xml | @dimen/standard_weather_icon_size OK, @dimen/large_title_text_size OK, @dimen/title_text_size OK, @dimen/subtitle_text_size OK, @dimen/content_text_size OK | Yes |
| main/xml/live_wallpaper.xml | @drawable/live_wallpaper_thumbnail OK, @string/brand_name OK | Yes |
| main/xml/widget_clock_day_details.xml | @dimen/widget_grid_4 OK, @dimen/widget_grid_2 OK, @dimen/widget_grid_3 OK, @dimen/widget_grid_1 OK, @layout/widget_clock_day_details OK, @drawable/widget_clock_day_details OK | Yes |
| main/xml/widget_clock_day_horizontal.xml | @dimen/widget_grid_4 OK, @dimen/widget_grid_1 OK, @dimen/widget_grid_3 OK, @layout/widget_clock_day_horizontal OK, @drawable/widget_clock_day_horizontal OK | Yes |
| main/xml/widget_clock_day_vertical.xml | @dimen/widget_grid_3 OK, @dimen/widget_grid_2 OK, @dimen/widget_grid_1 OK, @layout/widget_clock_day_symmetry OK, @drawable/widget_clock_day_vertical OK | Yes |
| main/xml/widget_clock_day_week.xml | @dimen/widget_grid_4 OK, @dimen/widget_grid_2 OK, @dimen/widget_grid_3 OK, @dimen/widget_grid_1 OK, @layout/widget_clock_day_week OK, @drawable/widget_clock_day_week OK | Yes |

## Qualifier Mappings Applied

| Android Qualifier Dir | HarmonyOS Qualifier | Count |
|---|---|---|
| anim | base | 1 |
| animator | base | 1 |
| drawable | base | 4 |
| drawable-night | dark | 1 |
| drawable-v24 | base | 1 |
| font | base | 1 |
| font-v26 | base | 1 |
| layout | base | 1 |
| layout-v26 | base | 1 |
| layout-w640dp | SKIPPED | 1 |
| menu | base | 1 |
| menu-w640dp | SKIPPED | 1 |
| mipmap-anydpi-v26 | base | 2 |
| mipmap-hdpi | ldpi | 2 |
| mipmap-mdpi | mdpi | 2 |
| mipmap-xhdpi | xldpi | 2 |
| mipmap-xxhdpi | xxldpi | 2 |
| mipmap-xxxhdpi | xxxldpi | 2 |
| raw | base | 1 |
| values | base | 4 |
| values-ar | ar | 1 |
| values-az | az | 1 |
| values-be | be | 1 |
| values-bg | bg | 1 |
| values-bn | bn | 1 |
| values-bs | bs | 1 |
| values-ca | ca | 1 |
| values-ckb | ckb | 1 |
| values-cs | cs | 1 |
| values-da | da | 1 |
| values-de | de | 1 |
| values-el | el | 1 |
| values-en-rAU | en_AU | 1 |
| values-en-rCA | en_CA | 1 |
| values-en-rGB | en_GB | 1 |
| values-en-rUS | en_US | 1 |
| values-eo | eo | 1 |
| values-es | es | 1 |
| values-et | et | 1 |
| values-eu | eu | 1 |
| values-fa | fa | 1 |
| values-fi | fi | 1 |
| values-fr | fr | 1 |
| values-ga | ga | 1 |
| values-gl | gl | 1 |
| values-he | he | 1 |
| values-hi | hi | 1 |
| values-hr | hr | 1 |
| values-hu | hu | 1 |
| values-ia | ia | 1 |
| values-id | id | 1 |
| values-in | in | 1 |
| values-is | is | 1 |
| values-it | it | 1 |
| values-iw | iw | 1 |
| values-ja | ja | 1 |
| values-kab | kab | 1 |
| values-ko | ko | 1 |
| values-lt | lt | 1 |
| values-lv | lv | 1 |
| values-mk | mk | 1 |
| values-mr | mr | 1 |
| values-nb-rNO | nb_NO | 1 |
| values-night | dark | 1 |
| values-night-v31 | dark | 2 |
| values-night-v34 | dark | 1 |
| values-night-v35 | dark | 1 |
| values-nl | nl | 1 |
| values-oc | oc | 1 |
| values-pl | pl | 1 |
| values-pt | pt | 1 |
| values-pt-rBR | pt_BR | 1 |
| values-ro | ro | 1 |
| values-ru | ru | 1 |
| values-sk | sk | 1 |
| values-sl-rSI | sl_SI | 1 |
| values-sr | sr | 1 |
| values-sv | sv | 1 |
| values-ta | ta | 1 |
| values-th | th | 1 |
| values-tr | tr | 1 |
| values-uk | uk | 1 |
| values-v26 | base | 1 |
| values-v28 | base | 1 |
| values-v29 | base | 1 |
| values-v31 | base | 1 |
| values-v34 | base | 1 |
| values-v35 | base | 1 |
| values-vi | vi | 1 |
| values-xhdpi | xldpi | 1 |
| values-xxhdpi | xxldpi | 1 |
| values-xxxhdpi | xxxldpi | 1 |
| values-zh-rCN | zh_CN | 1 |
| values-zh-rHK | zh_HK | 1 |
| values-zh-rTW | zh_TW | 1 |
| xml | base | 3 |
| xml-v28 | base | 1 |

## Successfully Converted Resources (first 200 of 331)

| Android Source | HarmonyOS Target | Type | Notes |
|---|---|---|---|
| main/drawable/arrow_east.xml | entry\src\main\resources\base\media\arrow_east.svg | xml-vector | ->svg |
| main/drawable/arrow_north.xml | entry\src\main\resources\base\media\arrow_north.svg | xml-vector | ->svg |
| main/drawable/arrow_north_east.xml | entry\src\main\resources\base\media\arrow_north_east.svg | xml-vector | ->svg |
| main/drawable/arrow_north_west.xml | entry\src\main\resources\base\media\arrow_north_west.svg | xml-vector | ->svg |
| main/drawable/arrow_south.xml | entry\src\main\resources\base\media\arrow_south.svg | xml-vector | ->svg |
| main/drawable/arrow_south_east.xml | entry\src\main\resources\base\media\arrow_south_east.svg | xml-vector | ->svg |
| main/drawable/arrow_south_west.xml | entry\src\main\resources\base\media\arrow_south_west.svg | xml-vector | ->svg |
| main/drawable/arrow_west.xml | entry\src\main\resources\base\media\arrow_west.svg | xml-vector | ->svg |
| main/drawable/clock_dial_dark.png | entry\src\main\resources\base\media\clock_dial_dark.png | drawable | image copy |
| main/drawable/clock_dial_light.png | entry\src\main\resources\base\media\clock_dial_light.png | drawable | image copy |
| main/drawable/clock_hour_dark.png | entry\src\main\resources\base\media\clock_hour_dark.png | drawable | image copy |
| main/drawable/clock_hour_light.png | entry\src\main\resources\base\media\clock_hour_light.png | drawable | image copy |
| main/drawable/clock_minute_dark.png | entry\src\main\resources\base\media\clock_minute_dark.png | drawable | image copy |
| main/drawable/clock_minute_light.png | entry\src\main\resources\base\media\clock_minute_light.png | drawable | image copy |
| main/drawable/clock_shape.xml | entry\src\main\resources\base\media\clock_shape.svg | xml-vector | ->svg |
| main/drawable/humidity_dew_point_circle.xml | entry\src\main\resources\base\media\humidity_dew_point_circle.svg | xml-shape | ->svg |
| main/drawable/humidity_percent_30.xml | entry\src\main\resources\base\media\humidity_percent_30.svg | xml-vector | ->svg |
| main/drawable/humidity_percent_50.xml | entry\src\main\resources\base\media\humidity_percent_50.svg | xml-vector | ->svg |
| main/drawable/humidity_percent_7.xml | entry\src\main\resources\base\media\humidity_percent_7.svg | xml-vector | ->svg |
| main/drawable/humidity_percent_75.xml | entry\src\main\resources\base\media\humidity_percent_75.svg | xml-vector | ->svg |
| main/drawable/humidity_percent_90.xml | entry\src\main\resources\base\media\humidity_percent_90.svg | xml-vector | ->svg |
| main/drawable/ic_about.xml | entry\src\main\resources\base\media\ic_about.svg | xml-vector | ->svg |
| main/drawable/ic_alert.xml | entry\src\main\resources\base\media\ic_alert.svg | xml-vector | ->svg |
| main/drawable/ic_allergy.xml | entry\src\main\resources\base\media\ic_allergy.svg | xml-vector | ->svg |
| main/drawable/ic_arrow_downward_alt.xml | entry\src\main\resources\base\media\ic_arrow_downward_alt.svg | xml-vector | ->svg |
| main/drawable/ic_arrow_upward_alt.xml | entry\src\main\resources\base\media\ic_arrow_upward_alt.svg | xml-vector | ->svg |
| main/drawable/ic_bug_report.xml | entry\src\main\resources\base\media\ic_bug_report.svg | xml-vector | ->svg |
| main/drawable/ic_calendar.xml | entry\src\main\resources\base\media\ic_calendar.svg | xml-vector | ->svg |
| main/drawable/ic_circle.xml | entry\src\main\resources\base\media\ic_circle.svg | xml-vector | ->svg |
| main/drawable/ic_close.xml | entry\src\main\resources\base\media\ic_close.svg | xml-vector | ->svg |
| main/drawable/ic_cloud.xml | entry\src\main\resources\base\media\ic_cloud.svg | xml-vector | ->svg |
| main/drawable/ic_code.xml | entry\src\main\resources\base\media\ic_code.svg | xml-vector | ->svg |
| main/drawable/ic_contract.xml | entry\src\main\resources\base\media\ic_contract.svg | xml-vector | ->svg |
| main/drawable/ic_delete.xml | entry\src\main\resources\base\media\ic_delete.svg | xml-vector | ->svg |
| main/drawable/ic_device_thermostat.xml | entry\src\main\resources\base\media\ic_device_thermostat.svg | xml-vector | ->svg |
| main/drawable/ic_dew_point.xml | entry\src\main\resources\base\media\ic_dew_point.svg | xml-vector | ->svg |
| main/drawable/ic_drag.xml | entry\src\main\resources\base\media\ic_drag.svg | xml-vector | ->svg |
| main/drawable/ic_edit.xml | entry\src\main\resources\base\media\ic_edit.svg | xml-vector | ->svg |
| main/drawable/ic_equal.xml | entry\src\main\resources\base\media\ic_equal.svg | xml-vector | ->svg |
| main/drawable/ic_error.xml | entry\src\main\resources\base\media\ic_error.svg | xml-vector | ->svg |
| main/drawable/ic_eye.xml | entry\src\main\resources\base\media\ic_eye.svg | xml-vector | ->svg |
| main/drawable/ic_factory.xml | entry\src\main\resources\base\media\ic_factory.svg | xml-vector | ->svg |
| main/drawable/ic_forum.xml | entry\src\main\resources\base\media\ic_forum.svg | xml-vector | ->svg |
| main/drawable/ic_gauge.xml | entry\src\main\resources\base\media\ic_gauge.svg | xml-vector | ->svg |
| main/drawable/ic_help.xml | entry\src\main\resources\base\media\ic_help.svg | xml-vector | ->svg |
| main/drawable/ic_home.xml | entry\src\main\resources\base\media\ic_home.svg | xml-vector | ->svg |
| main/drawable/ic_humidity_percentage.xml | entry\src\main\resources\base\media\ic_humidity_percentage.svg | xml-vector | ->svg |
| main/drawable/ic_list.xml | entry\src\main\resources\base\media\ic_list.svg | xml-vector | ->svg |
| main/drawable/ic_location.xml | entry\src\main\resources\base\media\ic_location.svg | xml-vector | ->svg |
| main/drawable/ic_mode_cool.xml | entry\src\main\resources\base\media\ic_mode_cool.svg | xml-vector | ->svg |
| main/drawable/ic_mode_heat.xml | entry\src\main\resources\base\media\ic_mode_heat.svg | xml-vector | ->svg |
| main/drawable/ic_more_vert.xml | entry\src\main\resources\base\media\ic_more_vert.svg | xml-vector | ->svg |
| main/drawable/ic_notifications.xml | entry\src\main\resources\base\media\ic_notifications.svg | xml-vector | ->svg |
| main/drawable/ic_open_in_new.xml | entry\src\main\resources\base\media\ic_open_in_new.svg | xml-vector | ->svg |
| main/drawable/ic_palette.xml | entry\src\main\resources\base\media\ic_palette.svg | xml-vector | ->svg |
| main/drawable/ic_precipitation.xml | entry\src\main\resources\base\media\ic_precipitation.svg | xml-vector | ->svg |
| main/drawable/ic_replay.xml | entry\src\main\resources\base\media\ic_replay.svg | xml-vector | ->svg |
| main/drawable/ic_running_in_background.xml | entry\src\main\resources\base\media\ic_running_in_background.svg | xml-vector | ->svg |
| main/drawable/ic_schedule.xml | entry\src\main\resources\base\media\ic_schedule.svg | xml-vector | ->svg |
| main/drawable/ic_search.xml | entry\src\main\resources\base\media\ic_search.svg | xml-vector | ->svg |
| main/drawable/ic_settings.xml | entry\src\main\resources\base\media\ic_settings.svg | xml-vector | ->svg |
| main/drawable/ic_shield_lock.xml | entry\src\main\resources\base\media\ic_shield_lock.svg | xml-vector | ->svg |
| main/drawable/ic_sunshine_duration.xml | entry\src\main\resources\base\media\ic_sunshine_duration.svg | xml-vector | ->svg |
| main/drawable/ic_sync.xml | entry\src\main\resources\base\media\ic_sync.svg | xml-vector | ->svg |
| main/drawable/ic_time.xml | entry\src\main\resources\base\media\ic_time.svg | xml-vector | ->svg |
| main/drawable/ic_toolbar_back.xml | entry\src\main\resources\base\media\ic_toolbar_back.svg | xml-vector | ->svg |
| main/drawable/ic_top.xml | entry\src\main\resources\base\media\ic_top.svg | xml-vector | ->svg |
| main/drawable/ic_twilight.xml | entry\src\main\resources\base\media\ic_twilight.svg | xml-vector | ->svg |
| main/drawable/ic_umbrella.xml | entry\src\main\resources\base\media\ic_umbrella.svg | xml-vector | ->svg |
| main/drawable/ic_uv.xml | entry\src\main\resources\base\media\ic_uv.svg | xml-vector | ->svg |
| main/drawable/ic_warning.xml | entry\src\main\resources\base\media\ic_warning.svg | xml-vector | ->svg |
| main/drawable/ic_water.xml | entry\src\main\resources\base\media\ic_water.svg | xml-vector | ->svg |
| main/drawable/ic_water_percent.xml | entry\src\main\resources\base\media\ic_water_percent.svg | xml-vector | ->svg |
| main/drawable/ic_widgets.xml | entry\src\main\resources\base\media\ic_widgets.svg | xml-vector | ->svg |
| main/drawable/ic_wind.xml | entry\src\main\resources\base\media\ic_wind.svg | xml-vector | ->svg |
| main/drawable/live_wallpaper_thumbnail.png | entry\src\main\resources\base\media\live_wallpaper_thumbnail.png | drawable | image copy |
| main/drawable/shortcuts_clear_day.png | entry\src\main\resources\base\media\shortcuts_clear_day.png | drawable | image copy |
| main/drawable/shortcuts_clear_day_foreground.png | entry\src\main\resources\base\media\shortcuts_clear_day_foreground.png | drawable | image copy |
| main/drawable/shortcuts_clear_night.png | entry\src\main\resources\base\media\shortcuts_clear_night.png | drawable | image copy |
| main/drawable/shortcuts_clear_night_foreground.png | entry\src\main\resources\base\media\shortcuts_clear_night_foreground.png | drawable | image copy |
| main/drawable/shortcuts_cloudy.png | entry\src\main\resources\base\media\shortcuts_cloudy.png | drawable | image copy |
| main/drawable/shortcuts_cloudy_foreground.png | entry\src\main\resources\base\media\shortcuts_cloudy_foreground.png | drawable | image copy |
| main/drawable/shortcuts_fog.png | entry\src\main\resources\base\media\shortcuts_fog.png | drawable | image copy |
| main/drawable/shortcuts_fog_foreground.png | entry\src\main\resources\base\media\shortcuts_fog_foreground.png | drawable | image copy |
| main/drawable/shortcuts_hail.png | entry\src\main\resources\base\media\shortcuts_hail.png | drawable | image copy |
| main/drawable/shortcuts_hail_foreground.png | entry\src\main\resources\base\media\shortcuts_hail_foreground.png | drawable | image copy |
| main/drawable/shortcuts_haze.png | entry\src\main\resources\base\media\shortcuts_haze.png | drawable | image copy |
| main/drawable/shortcuts_haze_foreground.png | entry\src\main\resources\base\media\shortcuts_haze_foreground.png | drawable | image copy |
| main/drawable/shortcuts_partly_cloudy_day.png | entry\src\main\resources\base\media\shortcuts_partly_cloudy_day.png | drawable | image copy |
| main/drawable/shortcuts_partly_cloudy_day_foreground.png | entry\src\main\resources\base\media\shortcuts_partly_cloudy_day_foreground.png | drawable | image copy |
| main/drawable/shortcuts_partly_cloudy_night.png | entry\src\main\resources\base\media\shortcuts_partly_cloudy_night.png | drawable | image copy |
| main/drawable/shortcuts_partly_cloudy_night_foreground.png | entry\src\main\resources\base\media\shortcuts_partly_cloudy_night_foreground.png | drawable | image copy |
| main/drawable/shortcuts_rain.png | entry\src\main\resources\base\media\shortcuts_rain.png | drawable | image copy |
| main/drawable/shortcuts_rain_foreground.png | entry\src\main\resources\base\media\shortcuts_rain_foreground.png | drawable | image copy |
| main/drawable/shortcuts_refresh.png | entry\src\main\resources\base\media\shortcuts_refresh.png | drawable | image copy |
| main/drawable/shortcuts_refresh_foreground.png | entry\src\main\resources\base\media\shortcuts_refresh_foreground.png | drawable | image copy |
| main/drawable/shortcuts_sleet.png | entry\src\main\resources\base\media\shortcuts_sleet.png | drawable | image copy |
| main/drawable/shortcuts_sleet_foreground.png | entry\src\main\resources\base\media\shortcuts_sleet_foreground.png | drawable | image copy |
| main/drawable/shortcuts_snow.png | entry\src\main\resources\base\media\shortcuts_snow.png | drawable | image copy |
| main/drawable/shortcuts_snow_foreground.png | entry\src\main\resources\base\media\shortcuts_snow_foreground.png | drawable | image copy |
| main/drawable/shortcuts_thunder.png | entry\src\main\resources\base\media\shortcuts_thunder.png | drawable | image copy |
| main/drawable/shortcuts_thunder_foreground.png | entry\src\main\resources\base\media\shortcuts_thunder_foreground.png | drawable | image copy |
| main/drawable/shortcuts_thunderstorm.png | entry\src\main\resources\base\media\shortcuts_thunderstorm.png | drawable | image copy |
| main/drawable/shortcuts_thunderstorm_foreground.png | entry\src\main\resources\base\media\shortcuts_thunderstorm_foreground.png | drawable | image copy |
| main/drawable/shortcuts_wind.png | entry\src\main\resources\base\media\shortcuts_wind.png | drawable | image copy |
| main/drawable/shortcuts_wind_foreground.png | entry\src\main\resources\base\media\shortcuts_wind_foreground.png | drawable | image copy |
| main/drawable/star_1.png | entry\src\main\resources\base\media\star_1.png | drawable | image copy |
| main/drawable/star_2.png | entry\src\main\resources\base\media\star_2.png | drawable | image copy |
| main/drawable/uv_extreme.xml | entry\src\main\resources\base\media\uv_extreme.svg | xml-vector | ->svg |
| main/drawable/uv_high.xml | entry\src\main\resources\base\media\uv_high.svg | xml-vector | ->svg |
| main/drawable/uv_low.xml | entry\src\main\resources\base\media\uv_low.svg | xml-vector | ->svg |
| main/drawable/uv_moderate.xml | entry\src\main\resources\base\media\uv_moderate.svg | xml-vector | ->svg |
| main/drawable/uv_unknown.xml | entry\src\main\resources\base\media\uv_unknown.svg | xml-vector | ->svg |
| main/drawable/uv_very_high.xml | entry\src\main\resources\base\media\uv_very_high.svg | xml-vector | ->svg |
| main/drawable/visibility_shape.xml | entry\src\main\resources\base\media\visibility_shape.svg | xml-vector | ->svg |
| main/drawable/weather_clear_day.png | entry\src\main\resources\base\media\weather_clear_day.png | drawable | image copy |
| main/drawable/weather_clear_day_1.png | entry\src\main\resources\base\media\weather_clear_day_1.png | drawable | image copy |
| main/drawable/weather_clear_day_2.png | entry\src\main\resources\base\media\weather_clear_day_2.png | drawable | image copy |
| main/drawable/weather_clear_day_mini_dark.png | entry\src\main\resources\base\media\weather_clear_day_mini_dark.png | drawable | image copy |
| main/drawable/weather_clear_day_mini_grey.png | entry\src\main\resources\base\media\weather_clear_day_mini_grey.png | drawable | image copy |
| main/drawable/weather_clear_day_mini_light.png | entry\src\main\resources\base\media\weather_clear_day_mini_light.png | drawable | image copy |
| main/drawable/weather_clear_day_mini_xml.xml | entry\src\main\resources\base\media\weather_clear_day_mini_xml.svg | xml-vector | ->svg |
| main/drawable/weather_clear_night.png | entry\src\main\resources\base\media\weather_clear_night.png | drawable | image copy |
| main/drawable/weather_clear_night_mini_dark.png | entry\src\main\resources\base\media\weather_clear_night_mini_dark.png | drawable | image copy |
| main/drawable/weather_clear_night_mini_grey.png | entry\src\main\resources\base\media\weather_clear_night_mini_grey.png | drawable | image copy |
| main/drawable/weather_clear_night_mini_light.png | entry\src\main\resources\base\media\weather_clear_night_mini_light.png | drawable | image copy |
| main/drawable/weather_clear_night_mini_xml.xml | entry\src\main\resources\base\media\weather_clear_night_mini_xml.svg | xml-vector | ->svg |
| main/drawable/weather_cloudy.png | entry\src\main\resources\base\media\weather_cloudy.png | drawable | image copy |
| main/drawable/weather_cloudy_1.png | entry\src\main\resources\base\media\weather_cloudy_1.png | drawable | image copy |
| main/drawable/weather_cloudy_2.png | entry\src\main\resources\base\media\weather_cloudy_2.png | drawable | image copy |
| main/drawable/weather_cloudy_mini_dark.png | entry\src\main\resources\base\media\weather_cloudy_mini_dark.png | drawable | image copy |
| main/drawable/weather_cloudy_mini_grey.png | entry\src\main\resources\base\media\weather_cloudy_mini_grey.png | drawable | image copy |
| main/drawable/weather_cloudy_mini_light.png | entry\src\main\resources\base\media\weather_cloudy_mini_light.png | drawable | image copy |
| main/drawable/weather_cloudy_mini_xml.xml | entry\src\main\resources\base\media\weather_cloudy_mini_xml.svg | xml-vector | ->svg |
| main/drawable/weather_fog.png | entry\src\main\resources\base\media\weather_fog.png | drawable | image copy |
| main/drawable/weather_fog_mini_dark.png | entry\src\main\resources\base\media\weather_fog_mini_dark.png | drawable | image copy |
| main/drawable/weather_fog_mini_grey.png | entry\src\main\resources\base\media\weather_fog_mini_grey.png | drawable | image copy |
| main/drawable/weather_fog_mini_light.png | entry\src\main\resources\base\media\weather_fog_mini_light.png | drawable | image copy |
| main/drawable/weather_fog_mini_xml.xml | entry\src\main\resources\base\media\weather_fog_mini_xml.svg | xml-vector | ->svg |
| main/drawable/weather_hail.png | entry\src\main\resources\base\media\weather_hail.png | drawable | image copy |
| main/drawable/weather_hail_1.png | entry\src\main\resources\base\media\weather_hail_1.png | drawable | image copy |
| main/drawable/weather_hail_2.png | entry\src\main\resources\base\media\weather_hail_2.png | drawable | image copy |
| main/drawable/weather_hail_3.png | entry\src\main\resources\base\media\weather_hail_3.png | drawable | image copy |
| main/drawable/weather_hail_mini_dark.png | entry\src\main\resources\base\media\weather_hail_mini_dark.png | drawable | image copy |
| main/drawable/weather_hail_mini_grey.png | entry\src\main\resources\base\media\weather_hail_mini_grey.png | drawable | image copy |
| main/drawable/weather_hail_mini_light.png | entry\src\main\resources\base\media\weather_hail_mini_light.png | drawable | image copy |
| main/drawable/weather_hail_mini_xml.xml | entry\src\main\resources\base\media\weather_hail_mini_xml.svg | xml-vector | ->svg |
| main/drawable/weather_haze.png | entry\src\main\resources\base\media\weather_haze.png | drawable | image copy |
| main/drawable/weather_haze_1.png | entry\src\main\resources\base\media\weather_haze_1.png | drawable | image copy |
| main/drawable/weather_haze_2.png | entry\src\main\resources\base\media\weather_haze_2.png | drawable | image copy |
| main/drawable/weather_haze_3.png | entry\src\main\resources\base\media\weather_haze_3.png | drawable | image copy |
| main/drawable/weather_haze_mini_dark.png | entry\src\main\resources\base\media\weather_haze_mini_dark.png | drawable | image copy |
| main/drawable/weather_haze_mini_grey.png | entry\src\main\resources\base\media\weather_haze_mini_grey.png | drawable | image copy |
| main/drawable/weather_haze_mini_light.png | entry\src\main\resources\base\media\weather_haze_mini_light.png | drawable | image copy |
| main/drawable/weather_haze_mini_xml.xml | entry\src\main\resources\base\media\weather_haze_mini_xml.svg | xml-vector | ->svg |
| main/drawable/weather_partly_cloudy_day.png | entry\src\main\resources\base\media\weather_partly_cloudy_day.png | drawable | image copy |
| main/drawable/weather_partly_cloudy_day_1.png | entry\src\main\resources\base\media\weather_partly_cloudy_day_1.png | drawable | image copy |
| main/drawable/weather_partly_cloudy_day_2.png | entry\src\main\resources\base\media\weather_partly_cloudy_day_2.png | drawable | image copy |
| main/drawable/weather_partly_cloudy_day_3.png | entry\src\main\resources\base\media\weather_partly_cloudy_day_3.png | drawable | image copy |
| main/drawable/weather_partly_cloudy_day_mini_dark.png | entry\src\main\resources\base\media\weather_partly_cloudy_day_mini_dark.png | drawable | image copy |
| main/drawable/weather_partly_cloudy_day_mini_grey.png | entry\src\main\resources\base\media\weather_partly_cloudy_day_mini_grey.png | drawable | image copy |
| main/drawable/weather_partly_cloudy_day_mini_light.png | entry\src\main\resources\base\media\weather_partly_cloudy_day_mini_light.png | drawable | image copy |
| main/drawable/weather_partly_cloudy_day_mini_xml.xml | entry\src\main\resources\base\media\weather_partly_cloudy_day_mini_xml.svg | xml-vector | ->svg |
| main/drawable/weather_partly_cloudy_night.png | entry\src\main\resources\base\media\weather_partly_cloudy_night.png | drawable | image copy |
| main/drawable/weather_partly_cloudy_night_1.png | entry\src\main\resources\base\media\weather_partly_cloudy_night_1.png | drawable | image copy |
| main/drawable/weather_partly_cloudy_night_2.png | entry\src\main\resources\base\media\weather_partly_cloudy_night_2.png | drawable | image copy |
| main/drawable/weather_partly_cloudy_night_mini_dark.png | entry\src\main\resources\base\media\weather_partly_cloudy_night_mini_dark.png | drawable | image copy |
| main/drawable/weather_partly_cloudy_night_mini_grey.png | entry\src\main\resources\base\media\weather_partly_cloudy_night_mini_grey.png | drawable | image copy |
| main/drawable/weather_partly_cloudy_night_mini_light.png | entry\src\main\resources\base\media\weather_partly_cloudy_night_mini_light.png | drawable | image copy |
| main/drawable/weather_partly_cloudy_night_mini_xml.xml | entry\src\main\resources\base\media\weather_partly_cloudy_night_mini_xml.svg | xml-vector | ->svg |
| main/drawable/weather_rain.png | entry\src\main\resources\base\media\weather_rain.png | drawable | image copy |
| main/drawable/weather_rain_1.png | entry\src\main\resources\base\media\weather_rain_1.png | drawable | image copy |
| main/drawable/weather_rain_2.png | entry\src\main\resources\base\media\weather_rain_2.png | drawable | image copy |
| main/drawable/weather_rain_3.png | entry\src\main\resources\base\media\weather_rain_3.png | drawable | image copy |
| main/drawable/weather_rain_mini_dark.png | entry\src\main\resources\base\media\weather_rain_mini_dark.png | drawable | image copy |
| main/drawable/weather_rain_mini_grey.png | entry\src\main\resources\base\media\weather_rain_mini_grey.png | drawable | image copy |
| main/drawable/weather_rain_mini_light.png | entry\src\main\resources\base\media\weather_rain_mini_light.png | drawable | image copy |
| main/drawable/weather_rain_mini_xml.xml | entry\src\main\resources\base\media\weather_rain_mini_xml.svg | xml-vector | ->svg |
| main/drawable/weather_sleet.png | entry\src\main\resources\base\media\weather_sleet.png | drawable | image copy |
| main/drawable/weather_sleet_1.png | entry\src\main\resources\base\media\weather_sleet_1.png | drawable | image copy |
| main/drawable/weather_sleet_2.png | entry\src\main\resources\base\media\weather_sleet_2.png | drawable | image copy |
| main/drawable/weather_sleet_3.png | entry\src\main\resources\base\media\weather_sleet_3.png | drawable | image copy |
| main/drawable/weather_sleet_mini_dark.png | entry\src\main\resources\base\media\weather_sleet_mini_dark.png | drawable | image copy |
| main/drawable/weather_sleet_mini_grey.png | entry\src\main\resources\base\media\weather_sleet_mini_grey.png | drawable | image copy |
| main/drawable/weather_sleet_mini_light.png | entry\src\main\resources\base\media\weather_sleet_mini_light.png | drawable | image copy |
| main/drawable/weather_sleet_mini_xml.xml | entry\src\main\resources\base\media\weather_sleet_mini_xml.svg | xml-vector | ->svg |
| main/drawable/weather_snow.png | entry\src\main\resources\base\media\weather_snow.png | drawable | image copy |
| main/drawable/weather_snow_1.png | entry\src\main\resources\base\media\weather_snow_1.png | drawable | image copy |
| main/drawable/weather_snow_2.png | entry\src\main\resources\base\media\weather_snow_2.png | drawable | image copy |
| main/drawable/weather_snow_3.png | entry\src\main\resources\base\media\weather_snow_3.png | drawable | image copy |
| main/drawable/weather_snow_mini_dark.png | entry\src\main\resources\base\media\weather_snow_mini_dark.png | drawable | image copy |
| main/drawable/weather_snow_mini_grey.png | entry\src\main\resources\base\media\weather_snow_mini_grey.png | drawable | image copy |
| main/drawable/weather_snow_mini_light.png | entry\src\main\resources\base\media\weather_snow_mini_light.png | drawable | image copy |
| main/drawable/weather_snow_mini_xml.xml | entry\src\main\resources\base\media\weather_snow_mini_xml.svg | xml-vector | ->svg |
| main/drawable/weather_thunder.png | entry\src\main\resources\base\media\weather_thunder.png | drawable | image copy |
| main/drawable/weather_thunder_1.png | entry\src\main\resources\base\media\weather_thunder_1.png | drawable | image copy |
| main/drawable/weather_thunder_2.png | entry\src\main\resources\base\media\weather_thunder_2.png | drawable | image copy |
| main/drawable/weather_thunder_mini_dark.png | entry\src\main\resources\base\media\weather_thunder_mini_dark.png | drawable | image copy |
| main/drawable/weather_thunder_mini_grey.png | entry\src\main\resources\base\media\weather_thunder_mini_grey.png | drawable | image copy |
| main/drawable/weather_thunder_mini_light.png | entry\src\main\resources\base\media\weather_thunder_mini_light.png | drawable | image copy |

## Unmappable Resources

| Android Source | Reason |
|---|---|
| main/values/attrs.xml#attr/colorTitleText | <attr> has no HarmonyOS equivalent |
| main/values/attrs.xml#attr/colorBodyText | <attr> has no HarmonyOS equivalent |
| main/values/attrs.xml#attr/colorCaptionText | <attr> has no HarmonyOS equivalent |
| main/values/attrs.xml#attr/colorMainCardBackground | <attr> has no HarmonyOS equivalent |
| main/values/attrs.xml#attr/colorPrecipitationProbability | <attr> has no HarmonyOS equivalent |
| main/values/attrs.xml#declare-styleable/InkPageIndicator | <declare-styleable> has no HarmonyOS equivalent |
| main/values/attrs.xml#declare-styleable/SwitchImageButton | <declare-styleable> has no HarmonyOS equivalent |
| main/values/attrs.xml#declare-styleable/ArcProgress | <declare-styleable> has no HarmonyOS equivalent |
| main/values/attrs.xml#declare-styleable/AnimatableIconView | <declare-styleable> has no HarmonyOS equivalent |
| main/values/attrs.xml#declare-styleable/TagView | <declare-styleable> has no HarmonyOS equivalent |
| main/values/attrs.xml#declare-styleable/SlidingItemContainerLayout | <declare-styleable> has no HarmonyOS equivalent |
| main/values/attrs.xml#declare-styleable/DrawerLayout | <declare-styleable> has no HarmonyOS equivalent |
| main/values/ids.xml#item/tag_icon_day | <item> has no HarmonyOS equivalent |
| main/values/ids.xml#item/tag_icon_night | <item> has no HarmonyOS equivalent |
| main/values/ids.xml#item/tag_icon_top | <item> has no HarmonyOS equivalent |
| main/values/ids.xml#item/tag_icon_bottom | <item> has no HarmonyOS equivalent |
| main/values/styles.xml#style/BreezyWeatherTheme | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/BreezyWeatherTheme.Main | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/BreezyWeatherTheme.Search | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/BreezyWeatherTheme.AppBarTheme | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/BreezyWeatherTheme.ToolbarTheme | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/material_card | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/BreezyWeather.Widget.Background | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/widget_background_card | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/week_weather_week_info | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/material_icon | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/widget_week_icon | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/large_title_text | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/title_text | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/content_text | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/subtitle_text | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/notification_large_title_text | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/notification_title_text | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/notification_content_text | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/notification_subtitle_text | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/spinner_item | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/my_switch | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/material_button | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/activity_create_widget_done_button | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/material_image_button | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/widget_text_clock | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/widget_text_clock_aa | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/widget_text_clock_analog | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/widget_text_clock_analog.Light | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/widget_text_clock_analog.Dark | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/widget_large_title_text | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/widget_title_text | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/widget_content_text | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/widget_subtitle_text | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/widget_progress | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/NowcastingChart | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/Weather.TextAppearance.MainBlock.NumberDigit | <style> has no HarmonyOS equivalent |
| main/values/styles.xml#style/Weather.TextAppearance.MainBlock.Clock | <style> has no HarmonyOS equivalent |
| main/values/themes.xml#style/BreezyWeatherAndroidSWidget | <style> has no HarmonyOS equivalent |
| main/values-night/styles.xml#style/widget_text_clock | <style> has no HarmonyOS equivalent |
| main/values-night/styles.xml#style/widget_text_clock_aa | <style> has no HarmonyOS equivalent |
| main/values-night/styles.xml#style/widget_text_clock_analog | <style> has no HarmonyOS equivalent |
| main/values-night/styles.xml#style/widget_large_title_text | <style> has no HarmonyOS equivalent |
| main/values-night/styles.xml#style/widget_title_text | <style> has no HarmonyOS equivalent |
| main/values-night/styles.xml#style/widget_content_text | <style> has no HarmonyOS equivalent |
| main/values-night/styles.xml#style/widget_subtitle_text | <style> has no HarmonyOS equivalent |
| main/values-v26/styles.xml#style/Weather.TextAppearance.MainBlock.Clock | <style> has no HarmonyOS equivalent |
| main/values-v28/styles.xml#style/Weather.TextAppearance.MainBlock.NumberDigit | <style> has no HarmonyOS equivalent |
| main/values-v28/styles.xml#style/Weather.TextAppearance.MainBlock.Clock | <style> has no HarmonyOS equivalent |
| main/values-v29/styles.xml#style/notification_large_title_text | <style> has no HarmonyOS equivalent |
| main/values-v29/styles.xml#style/notification_title_text | <style> has no HarmonyOS equivalent |
| main/values-v29/styles.xml#style/notification_content_text | <style> has no HarmonyOS equivalent |
| main/values-v29/styles.xml#style/notification_subtitle_text | <style> has no HarmonyOS equivalent |
| main/values-v29/styles.xml#style/BreezyWeatherAndroidSWidget | <style> has no HarmonyOS equivalent |
| main/values-v31/themes.xml#style/BreezyWeatherAndroidSWidget | <style> has no HarmonyOS equivalent |
| main/anim/slide_in_left.xml | anim has no HarmonyOS equivalent |
| main/anim/slide_in_right.xml | anim has no HarmonyOS equivalent |
| main/anim/slide_out_left.xml | anim has no HarmonyOS equivalent |
| main/anim/slide_out_right.xml | anim has no HarmonyOS equivalent |
| main/animator/start_shine_1.xml | animator has no HarmonyOS equivalent |
| main/animator/start_shine_2.xml | animator has no HarmonyOS equivalent |
| main/animator/touch_raise.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_clear_day_1.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_clear_day_2.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_clear_night_1.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_cloudy_1.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_cloudy_2.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_fog_1.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_fog_2.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_fog_3.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_hail_1.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_hail_2.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_hail_3.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_haze_1.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_haze_2.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_haze_3.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_partly_cloudy_day_1.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_partly_cloudy_day_2.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_partly_cloudy_day_3.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_partly_cloudy_night_1.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_partly_cloudy_night_2.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_rain_1.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_rain_2.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_rain_3.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_sleet_1.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_sleet_2.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_sleet_3.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_snow_1.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_snow_2.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_snow_3.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_thunderstorm_1.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_thunderstorm_2.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_thunderstorm_3.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_thunder_1.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_thunder_2.xml | animator has no HarmonyOS equivalent |
| main/animator/weather_wind_1.xml | animator has no HarmonyOS equivalent |
| main/drawable/selectable_item_background.xml | XML drawable kind=ripple |
| main/drawable/selectable_item_background_borderless.xml | XML drawable kind=ripple |
| main/font/robotoflex_family.xml | Font XML family def |
| main/font-v26/robotoflex_family.xml | Font XML family def |
| main/layout/activity_card_display_manage.xml | layout has no HarmonyOS equivalent |
| main/layout/activity_daily_trend_display_manage.xml | layout has no HarmonyOS equivalent |
| main/layout/activity_hourly_trend_display_manage.xml | layout has no HarmonyOS equivalent |
| main/layout/activity_main.xml | layout has no HarmonyOS equivalent |
| main/layout/activity_preview_icon.xml | layout has no HarmonyOS equivalent |
| main/layout/activity_widget_config.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_air_quality.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_alert.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_astro.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_clock.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_daily_trend_card.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_header.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_hourly_trend_card.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_humidity.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_pollen.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_precipitation.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_precipitation_nowcast_card.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_pressure.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_uv.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_visibility.xml | layout has no HarmonyOS equivalent |
| main/layout/container_main_wind.xml | layout has no HarmonyOS equivalent |
| main/layout/container_snackbar_layout.xml | layout has no HarmonyOS equivalent |
| main/layout/container_snackbar_layout_card.xml | layout has no HarmonyOS equivalent |
| main/layout/container_snackbar_layout_inner.xml | layout has no HarmonyOS equivalent |
| main/layout/container_snackbar_layout_inner_card.xml | layout has no HarmonyOS equivalent |
| main/layout/dialog_adaptive_icon.xml | layout has no HarmonyOS equivalent |
| main/layout/dialog_animatable_icon.xml | layout has no HarmonyOS equivalent |
| main/layout/dialog_error_help.xml | layout has no HarmonyOS equivalent |
| main/layout/dialog_license_compliance.xml | layout has no HarmonyOS equivalent |
| main/layout/dialog_location_help.xml | layout has no HarmonyOS equivalent |
| main/layout/dialog_minimal_icon.xml | layout has no HarmonyOS equivalent |
| main/layout/dialog_source_no_longer_available_help.xml | layout has no HarmonyOS equivalent |
| main/layout/fragment_home.xml | layout has no HarmonyOS equivalent |
| main/layout/item_button.xml | layout has no HarmonyOS equivalent |
| main/layout/item_card_display.xml | layout has no HarmonyOS equivalent |
| main/layout/item_line.xml | layout has no HarmonyOS equivalent |
| main/layout/item_location_card.xml | layout has no HarmonyOS equivalent |
| main/layout/item_pollen_daily.xml | layout has no HarmonyOS equivalent |
| main/layout/item_tag.xml | layout has no HarmonyOS equivalent |
| main/layout/item_trend_daily.xml | layout has no HarmonyOS equivalent |
| main/layout/item_trend_hourly.xml | layout has no HarmonyOS equivalent |
| main/layout/item_weather_icon.xml | layout has no HarmonyOS equivalent |
| main/layout/item_weather_icon_title.xml | layout has no HarmonyOS equivalent |
| main/layout/notification_base.xml | layout has no HarmonyOS equivalent |
| main/layout/notification_big.xml | layout has no HarmonyOS equivalent |
| main/layout/notification_multi_city.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_details.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_details_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_horizontal.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_horizontal_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_mini.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_mini_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_rectangle.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_rectangle_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_symmetry.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_symmetry_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_temp.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_temp_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_tile.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_tile_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_vertical.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_vertical_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_week.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_clock_day_week_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_mini.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_mini_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_nano.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_nano_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_oreo.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_oreo_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_pixel.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_pixel_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_rectangle.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_rectangle_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_symmetry.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_symmetry_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_temp.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_temp_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_tile.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_tile_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_vertical.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_vertical_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_week_rectangle.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_week_rectangle_card.xml | layout has no HarmonyOS equivalent |
| main/layout/widget_day_week_symmetry.xml | layout has no HarmonyOS equivalent |
| ...(30 more)... | |

## Unmapped Directories (Unsupported Qualifiers)

| Android Source Dir | Reason |
|---|---|
| layout-w640dp | Unsupported qualifier: no HarmonyOS equivalent |
| menu-w640dp | Unsupported qualifier: no HarmonyOS equivalent |

## Verification
- All Android resources accounted for: Yes
- All real dependencies satisfied: No
- Wildcard false-positives suppressed: 24