my $x = "a"; my $rx = \$x; sub c { $x = 9; "c" } my %t = (v => $$rx =~ s/z/b/r, w => c()); print $t{v} // "u", "\n";
