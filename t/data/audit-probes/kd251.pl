my @a = (1, 2); my @o; for (@a) { (my $t = $_)++; push @o, $t } print "@o @a\n";
