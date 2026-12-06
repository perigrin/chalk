my $x = "a"; sub c { undef $x; "c" } my %t = (v => defined($x), w => c()); print $t{v} // "u", "\n";
