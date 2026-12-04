my $s = "abc"; my $l = \substr($s, 1, 1); $$l = "XX"; print "$s\n";
