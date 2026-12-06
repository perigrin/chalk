my $x = sub { 1 }; sub c { $x = sub { 9 }; "c" } my %t = (v => $x->(), w => c()); print $t{v} // "u", "\n";
