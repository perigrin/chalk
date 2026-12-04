use v5.38; my $n = 0; my $s = "aaa"; $s =~ s/a/$n++/ge; say "$s$n";
