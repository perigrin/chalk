my $x = "a"; my $w = \$x; sub c { $w = \"n"; "c" } my %t = (v => $$w, w => c()); print $t{v} // "u", "\n";
