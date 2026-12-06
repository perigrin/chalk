sub f1; print defined(&f1) ? "d" : "u", exists(&f1) ? "e" : "n", "\n";
