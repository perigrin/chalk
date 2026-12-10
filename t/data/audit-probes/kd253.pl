my @a = ('ab', 'cd'); my @o; for my $e (@a) { my $t; my $q = \($t = $e); $$q .= 'z'; push @o, $t } print "@o @a\n";
