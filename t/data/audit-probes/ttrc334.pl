my $x = "a"; sub rv { $x } sub c { $x = 9; "c" } my %t = (v => rv(), w => c()); print $t{v} // "u", "\n";
