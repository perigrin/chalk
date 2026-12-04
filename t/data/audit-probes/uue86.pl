my $s = "aaa"; my $c = 0; $s =~ s/a/$c++/ge; print "$s$c\n"; my $t = "a.b"; $t =~ s/\./\\./; my $q = quotemeta("a.b*c"); my $u = "x+y" =~ /^\Qx+y\E$/ ? "m" : "n"; print "$t$q$u\n";
