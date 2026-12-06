sub f1 { 1 } sub f2 { 2 } my %name = (\&f1 => "f1", \&f2 => "f2"); print join(",", map { $name{$_} } \&f2, \&f1), "\n";
