sub f1 { 1 } print defined(&f1) ? "d" : "u", defined(&f2) ? "d" : "u", exists(&f1) ? "e" : "n", "\n";
