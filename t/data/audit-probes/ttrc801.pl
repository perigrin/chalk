my $x = "a"; sub c { $x =~ /a/g; "c" } my %t = (v => pos($x), w => c()); print $t{v} // "u", "\n";
