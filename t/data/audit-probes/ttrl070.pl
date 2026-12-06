$_ = "abc"; my $r = /b/ ? "m" : "n"; s/b/B/; tr/a/A/; print "$r $_\n";
