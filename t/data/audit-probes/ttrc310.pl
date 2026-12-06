my $x = "a"; my $cp; sub c { $cp = 9; "c" } my %t = (v => ($cp = $x), w => c()); print $t{v} // "u", "\n";
