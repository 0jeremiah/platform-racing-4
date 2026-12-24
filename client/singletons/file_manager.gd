extends Node
## Manages file operations for the game, such as saving and loading levels.

var save_dir: String = "user://editor"
var directory: Dictionary = {
	"level": {
		"folder_dir": "/levels",
		"current_folder": "",
		"current_name": "",
		"current_comment": "",
		"name_for_json_file": "/level.json",
		"type_name": "level"
		},
	"block": {
		"folder_dir": "/blocks",
		"current_folder": "",
		"current_name": "",
		"current_comment": "",
		"name_for_json_file": "/block.json",
		"type_name": "block"
		}
}


func _ready() -> void:
	var editor_folder_is_outdated: bool = false
	var filenames := []
	var dir := DirAccess.open(save_dir)
	if dir and dir.dir_exists(save_dir):
		if !dir.dir_exists(save_dir + get_folder_dir("level")):
			filenames = DirAccess.get_files_at(save_dir)
			if !filenames.is_empty():
				for file in filenames.size():
					if filenames[file] == "":
						break
					if filenames[file].ends_with(".json"):
						editor_folder_is_outdated = true
	if editor_folder_is_outdated:
		update_editor_folder()


func set_current_folder(type: String, current_folder: String) -> void:
	if type not in directory:
		push_error("FileManager::set_current_folder() - unknown type: '" + type + "' found when setting the current folder.")
	directory[type].current_folder = current_folder


func set_current_name(type: String, current_name: String) -> void:
	if type not in directory:
		push_error("FileManager::set_current_name() - unknown type: '" + type + "' found when setting the current name.")
	directory[type].current_name = current_name


func set_current_comment(type: String, current_comment: String) -> void:
	if type not in directory:
		push_error("FileManager::set_current_comment() - unknown type: '" + type + "' found when setting the current comment.")
	directory[type].current_comment = current_comment


func get_folder_dir(type: String) -> String:
	if type not in directory:
		push_error("FileManager::get_folder_dir() - unknown type: '" + type + "' found when getting the folder directory.")
	return directory[type].folder_dir


func get_current_folder(type: String) -> String:
	if type not in directory:
		push_error("FileManager::get_current_folder() - unknown type: '" + type + "' found when getting the current folder.")
	return directory[type].current_folder


func get_current_name_and_comment(type: String) -> Dictionary:
	var current_dir = get_current_dir(type)
	if not FileAccess.file_exists(current_dir):
		return {"title": "", "comment": ""}

	var file := FileAccess.open(current_dir, FileAccess.READ)
	var level: Dictionary = JSON.parse_string(file.get_as_text())
	var title = level.get("title", "")
	var description = level.get("comment", "")
	file.close()
	return {"title": title, "comment": description}


func get_name_for_json_file(type: String) -> String:
	if type not in directory:
		push_error("FileManager::get_name_for_save_json() - unknown type: '" + type + "' found when getting the name for the JSON file.")
	return directory[type].name_for_json_file


func get_type_name(type: String) -> String:
	if type not in directory:
		push_error("FileManager::get_type_name() - unknown type: '" + type + "' found when getting the type name.")
	return directory[type].type_name


func get_current_dir(type: String) -> String:
	return save_dir + get_folder_dir(type) + "/" + get_current_folder(type) + get_name_for_json_file(type)


func get_folder_name(folder_name: String) -> String:
	return "/" + folder_name


func get_json_name(file_name: String) -> String:
	return "/" + file_name + ".json"


func list_saved_files(type: String) -> Array:
	var filenames := []
	var folder_dir = save_dir + get_folder_dir(type)
	var file_to_look_for = get_name_for_json_file(type)
	var dir := DirAccess.open(folder_dir)
	if dir and dir.dir_exists(folder_dir):
		var folder_names = Array(DirAccess.get_directories_at(folder_dir))
		folder_names.sort_custom(func(a, b): return a.naturalnocasecmp_to(b) > 0)
		for folder_name in folder_names:
			var folder = folder_dir + "/" + folder_name
			if !dir.dir_exists(folder):
				break
			var folder_file = folder + file_to_look_for
			if FileAccess.file_exists(folder_file):
				var file := FileAccess.open(folder_file, FileAccess.READ)
				var data: Dictionary = JSON.parse_string(file.get_as_text())
				var title = data.get("title", "")
				if title == "":
					title = folder_name
				var comment = data.get("comment", "")
				filenames.append({"folder": folder_name, "title": title, "comment": comment})
	return filenames
	

func find_name_for_folder(type: String) -> String:
	var folder_name = get_type_name(type)
	var file_directory = save_dir + get_folder_dir(type)
	var file_count = 1
	var filenames := []
	var dir := DirAccess.open(file_directory)
	if dir and dir.dir_exists(file_directory):
		filenames = DirAccess.get_directories_at(file_directory)
		file_count = filenames.size() + 1
		if dir.file_exists(file_directory + get_json_name(folder_name + str(file_count))):
			while dir.file_exists(file_directory + get_json_name(folder_name + str(file_count))):
				file_count += 1
		return folder_name + str(file_count)
	return ""
	


func save_to_file(type: String, data: Dictionary, new_name: String, new_description: String = "") -> String:
	var folder_dir = get_folder_dir(type)
	var file_to_save_to = get_name_for_json_file(type)
	if new_name == "":
		return ""
	# ensure level directory exists
	if !DirAccess.dir_exists_absolute(save_dir + folder_dir):
		DirAccess.make_dir_absolute(save_dir + folder_dir)
	# try to find a name for the level folder
	var list = list_saved_files(type)
	var possible_folder = ""
	for info in list:
		if info.title == new_name:
			possible_folder = info.folder
			break
	if possible_folder == "":
		possible_folder = find_name_for_folder(type)
	# save level to disk if we have a level folder name
	if possible_folder:
		var save_file_path: String = save_dir + folder_dir + get_folder_name(possible_folder)
		var file_path: String = save_file_path + file_to_save_to
		if !DirAccess.dir_exists_absolute(save_file_path):
			DirAccess.make_dir_absolute(save_file_path)
		var file := FileAccess.open(file_path, FileAccess.WRITE_READ)
		if type == "level":
			var blocks_path: String = save_file_path + "/blocks"
			var stamps_path: String = save_file_path + "/stamps"
			if !DirAccess.dir_exists_absolute(blocks_path):
				DirAccess.make_dir_absolute(blocks_path)
			if !DirAccess.dir_exists_absolute(stamps_path):
				DirAccess.make_dir_absolute(stamps_path)
		elif type == "block":
			var stamps_path: String = save_file_path + "/stamps"
			if !DirAccess.dir_exists_absolute(stamps_path):
				DirAccess.make_dir_absolute(stamps_path)
		var json_string := JSON.stringify(data)
		var encoded_data := Marshalls.utf8_to_base64(json_string)
		file.store_string(json_string)
		file.close()
		set_current_folder(type, possible_folder)
		set_current_name(type, new_name)
		set_current_comment(type, new_description)
		return encoded_data
	return ""


func delete_folder(type: String, folder: String) -> void:
	var folder_dir: String = save_dir + get_folder_dir(type) + get_folder_name(folder)
	if DirAccess.dir_exists_absolute(folder_dir):
		recursive_delete(folder_dir)


func recursive_delete(folder_dir: String):
	var remove_directories = DirAccess.get_directories_at(folder_dir)
	var remove_files = DirAccess.get_files_at(folder_dir)
	for remove_file in remove_files:
		DirAccess.remove_absolute(folder_dir.path_join(remove_file))
	for remove_directory in remove_directories:
		recursive_delete(folder_dir.path_join(remove_directory))
	DirAccess.remove_absolute(folder_dir)


func load_from_folder(type: String, folder: String = "") -> Dictionary:
	var save_file_path: String = save_dir + get_folder_dir(type) + "/" + folder + get_name_for_json_file(type)
	if !FileAccess.file_exists(save_file_path):
		return {}

	var file := FileAccess.open(save_file_path, FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	
	return data


func update_editor_folder():
	var filenames := []
	var dir := DirAccess.open(save_dir)
	if dir and dir.dir_exists(save_dir):
		var folder_dir = get_folder_dir("level")
		filenames = DirAccess.get_files_at(save_dir)
		if !filenames.is_empty():
			if not DirAccess.dir_exists_absolute(save_dir + folder_dir):
				DirAccess.make_dir_absolute(save_dir + folder_dir)
			for file in filenames.size():
				if filenames[file] == "":
					break
				if filenames[file].ends_with(".json"):
					var level_folder = "level" + str(file + 1)
					var save_level_folder_dir = save_dir + folder_dir + get_folder_name(level_folder)
					dir.make_dir(save_level_folder_dir)
					dir.rename(save_dir + "/" + filenames[file], save_level_folder_dir + "/temp_level.json")
					var level_file = FileAccess.open(save_level_folder_dir + "/temp_level.json", FileAccess.READ)
					var level: Dictionary = JSON.parse_string(level_file.get_as_text())
					level_file.close()
					var title = filenames[file].get_basename() if !level.has("title") else level.title
					var comment = "" if !level.has("description") else level.description
					level["title"] = str(title)
					level["comment"] = comment
					var json_string := JSON.stringify(level)
					var renamed_level_file = FileAccess.open(save_level_folder_dir + "/level.json", FileAccess.WRITE_READ)
					renamed_level_file.store_string(json_string)
					renamed_level_file.close()
					dir.remove(save_level_folder_dir + "/temp_level.json")
					dir.make_dir(save_level_folder_dir + "/blocks")
					dir.make_dir(save_level_folder_dir + "/stamps")
