extends Control

const CsvTranslations = preload("res://csv_translations.gd")
const CSV_PATH := "res://local_data/ui.csv"
const SYNTHETIC_CSV_PATH := "res://samples/synthetic.csv"

var registered_translations: Array[Translation] = []
var catalog_keys := PackedStringArray()
var locale_code := "en"
var status_label: Label
var key_picker: OptionButton
var values_field: LineEdit
var template_label: Label
var formatted_label: Label
var values_error: Label
var locale_buttons: Array[Button] = []
var using_synthetic := false
var named_token := RegEx.create_from_string(r"\{([^{}]*)\}")


func _ready() -> void:
    var system_font := SystemFont.new()
    system_font.font_names = PackedStringArray([
        "PingFang SC", "Microsoft YaHei", "Noto Sans CJK SC", "sans-serif"
    ])
    theme = Theme.new()
    theme.default_font = system_font
    theme.default_font_size = 20

    var scroll := ScrollContainer.new()
    # Preview text is already translated by tr(). Never look up the result or viewer UI as CSV keys.
    scroll.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(scroll)
    var margin := MarginContainer.new()
    margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    for side in ["left", "right", "top", "bottom"]:
        margin.add_theme_constant_override("margin_" + side, 24)
    scroll.add_child(margin)
    var page := VBoxContainer.new()
    page.add_theme_constant_override("separation", 14)
    margin.add_child(page)

    _add_label(page, "CSV localization example")
    _add_label(page, "Includes 3 original MIT synthetic examples, not the product's 24-entry sample or 96-entry catalog. No font is bundled.")
    status_label = _add_label(page, "")
    var buttons := HBoxContainer.new()
    page.add_child(buttons)
    for code in ["en", "zh_CN"]:
        var button := Button.new()
        button.text = "English" if code == "en" else "简体中文"
        button.pressed.connect(_set_locale.bind(code))
        buttons.add_child(button)
        locale_buttons.append(button)
    var reload_button := Button.new()
    reload_button.text = "Reload CSV"
    reload_button.pressed.connect(_reload_csv)
    buttons.add_child(reload_button)

    _add_label(page, "Choose a key from the loaded CSV")
    key_picker = OptionButton.new()
    key_picker.item_selected.connect(_on_key_selected)
    page.add_child(key_picker)
    _add_label(page, "Named values as a JSON object (names omit braces)")
    values_field = LineEdit.new()
    values_field.text = '{"count": "7", "route": "A"}'
    values_field.text_changed.connect(_on_values_changed)
    page.add_child(values_field)
    values_error = _add_label(page, "")
    _add_label(page, "Translated template")
    template_label = _add_label(page, "")
    _add_label(page, "Formatted result")
    formatted_label = _add_label(page, "")
    _add_label(page, "This viewer displays text. It implements no saving, audio controls, or gameplay.")
    _reload_csv()


func _add_label(parent: Node, text: String) -> Label:
    var label := Label.new()
    label.text = text
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    parent.add_child(label)
    return label


func _reload_csv() -> void:
    for translation in registered_translations:
        TranslationServer.remove_translation(translation)
    registered_translations.clear()
    catalog_keys.clear()
    key_picker.clear()
    template_label.text = ""
    formatted_label.text = ""
    values_error.text = ""
    # Only a missing optional local file selects the bundled synthetic data.
    # Invalid caller-supplied data must remain an error instead of being hidden.
    using_synthetic = not FileAccess.file_exists(CSV_PATH)
    var selected_path := SYNTHETIC_CSV_PATH if using_synthetic else CSV_PATH
    var loaded := CsvTranslations.load_csv(selected_path)
    var available: bool = loaded["ok"]
    key_picker.disabled = not available
    values_field.editable = available
    for button in locale_buttons:
        button.disabled = not available
    if not available:
        status_label.text = loaded["error"]
        return
    catalog_keys = loaded["keys"]
    for translation: Translation in loaded["translations"]:
        registered_translations.append(translation)
        TranslationServer.add_translation(translation)
    for key in catalog_keys:
        # A prefix keeps automatic Control translation from replacing the key list.
        key_picker.add_item("Key: " + key)
    key_picker.select(0)
    _set_locale(locale_code)


func _set_locale(code: String) -> void:
    locale_code = code
    TranslationServer.set_locale(code)
    var source := "3 synthetic examples (not the product sample or full catalog)" if using_synthetic else "Your local CSV"
    status_label.text = "%s; loaded %d keys; locale: %s" % [source, catalog_keys.size(), code]
    _refresh_text()


func _on_key_selected(_index: int) -> void:
    _refresh_text()


func _on_values_changed(_text: String) -> void:
    _refresh_text()


func _refresh_text() -> void:
    if catalog_keys.is_empty():
        return
    var key := catalog_keys[key_picker.selected]
    var translated := tr(key)
    template_label.text = translated
    var parser := JSON.new()
    if parser.parse(values_field.text) != OK:
        values_error.text = "Invalid values JSON: " + parser.get_error_message()
        formatted_label.text = ""
        return
    if not parser.data is Dictionary:
        values_error.text = "Values must be a JSON object, such as the supplied numeric example."
        formatted_label.text = ""
        return
    values_error.text = ""
    formatted_label.text = _fill_template(translated, parser.data)


func _fill_template(template: String, values: Dictionary) -> String:
    # Only scan the original template. A player name can itself contain "{count}".
    var parts := PackedStringArray()
    var offset := 0
    for token in named_token.search_all(template):
        var field := token.get_string(1)
        parts.append(template.substr(offset, token.get_start() - offset))
        parts.append(str(values[field]) if values.has(field) else token.get_string())
        offset = token.get_end()
    parts.append(template.substr(offset))
    return "".join(parts)
