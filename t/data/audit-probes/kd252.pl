my @a = ('ab', 'cd'); my @o; for my $e (@a) { (my $t = $e) .= 'z'; push @o, $t } print "@o @a\n";
