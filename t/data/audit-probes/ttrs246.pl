my $x = "a"; sub c { "c" } my %t = (v => $x =~ /(a)/, w => c()); print $t{v}, "\n";
