my $s = "aaa bbb"; (my $t = $s) =~ s/^(\w+) (\w+)$/$2 $1/; (my $u = $s) =~ s/\s+//; (my $v = $s) =~ s/a+|b+/X/g; (my $w = " pad ") =~ s/^\s+|\s+$//g; print "$t|$u|$v|$w|\n";
