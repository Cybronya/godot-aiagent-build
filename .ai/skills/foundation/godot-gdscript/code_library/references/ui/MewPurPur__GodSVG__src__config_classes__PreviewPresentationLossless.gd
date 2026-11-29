# Source:  https://github.com/MewPurPur/GodSVG/blob/52ad7944fcf981e80aee50b97022617a8b898905/src/config_classes/PreviewPresentationLossless.gd
# Repo:    MewPurPur/GodSVG (star 2784) | License: MIT | Collected: 2026-10-28
# Commit:  52ad7944fcf9
class_name PreviewPresentationLossless extends PreviewPresentation

func get_presentation_name() -> String:
	return Translator.translate("Lossless")

func get_extra_info() -> String:
	return Translator.translate("Lossless")

func get_equivalent_export_data() -> ImageExportData:
	return ImageExportDataPNG.new()
