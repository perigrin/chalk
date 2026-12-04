my $s = "aaa"; my $n = $s =~ s/a/b/; my $m = $s =~ s/a/b/g; my $o = $s =~ s/z/y/; print "$n$m", $o eq "" ? "e" : "n", "$s\n";
