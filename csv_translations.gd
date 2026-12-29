extends RefCounted

# Match the offline preview's JavaScript trim() check, including full-width spaces.
const BLANK_CHARS := (
    "\t\n\u000b\u000c\r \u00a0\u1680\u2000\u2001\u2002\u2003\u2004\u2005"
    + "\u2006\u2007\u2008\u2009\u200a\u2028\u2029\u202f\u205f\u3000\ufeff"
)


static func _is_blank(text: String) -> bool:
    for character in text:
        if not BLANK_CHARS.contains(character):
            return false
    return true


static func load_csv(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return _failure("Missing CSV: %s. See README.md for the bundled examples and optional local data." % path)
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return _failure("Could not open CSV: " + error_string(FileAccess.get_open_error()))

    var header := file.get_csv_line()
    for column in ["keys", "en", "zh_CN"]:
        if header.count(column) != 1:
            return _failure("CSV must contain exactly one keys, en, and zh_CN column.")
    for name in header:
        if name.strip_edges() in ["?context", "?plural"]:
            return _failure("This viewer cannot preview ?context or ?plural columns. Use Godot's CSV importer for these files.")
    var key_column := header.find("keys")
    var en_column := header.find("en")
    var zh_column := header.find("zh_CN")
    var english := Translation.new()
    english.set_locale("en")
    var chinese := Translation.new()
    chinese.set_locale("zh_CN")
    var keys := PackedStringArray()
    var seen := {}
    var record := 1

    while not file.eof_reached():
        var row := file.get_csv_line()
        record += 1
        if row.size() == 1 and row[0].strip_edges().is_empty():
            continue
        if row.size() != header.size():
            return _failure("CSV record %d has a different column count from the header." % record)
        var key := row[key_column]
        if key.strip_edges().is_empty() or key != key.strip_edges():
            return _failure("CSV record %d needs a nonempty key without outer whitespace." % record)
        if seen.has(key):
            return _failure("CSV record %d repeats a key." % record)
        if _is_blank(row[en_column]):
            return _failure("CSV record %d needs a nonblank English translation (en)." % record)
        if _is_blank(row[zh_column]):
            return _failure("CSV record %d needs a nonblank Chinese translation (zh_CN)." % record)
        seen[key] = true
        keys.append(key)
        english.add_message(key, row[en_column])
        chinese.add_message(key, row[zh_column])

    file.close()
    if keys.is_empty():
        return _failure("CSV contains no translation records.")
    return {"ok": true, "keys": keys, "translations": [english, chinese]}


static func _failure(message: String) -> Dictionary:
    return {"ok": false, "error": message}
