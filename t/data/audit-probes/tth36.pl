my $s = "aaa"; my $c = 0; $s =~ s/a/++$c/ge; my $t = "abc"; $t =~ s/(.)/$1$1/g; my $u = "abc"; $u =~ s/(?<=a)b/B/; my $v = "a.b.c"; $v =~ s/\./::/g; print "$s $t $u $v\n";
