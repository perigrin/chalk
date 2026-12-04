sub two { 2 } *alias = sub { 3 }; print alias(), "\n"; { no warnings; *two = sub { 4 }; } print two(), "\n";
