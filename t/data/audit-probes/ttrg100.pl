sub f1 { 1 } sub f2 { 2 } my %name = (\&f1 => "f1", \&f2 => "f2"); print $name{main->can("f2")} // "u", "\n";
