my $s = "aab"; $s =~ /a/g; my $t = join ",", pos($s), "x"; print "$t\n"; my $u = "" . pos($s); print "$u\n"; print pos($s) + 1, "\n";
