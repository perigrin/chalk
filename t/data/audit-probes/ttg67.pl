print defined(undef) ? 1 : 0, defined(0) ? 1 : 0, defined("") ? 1 : 0, (undef // "d"), (0 // "d"), ("" // "d"), (0 || "d"), ("" || "d"), ("0.0" || "d"), "\n";
