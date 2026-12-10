my %h = (k => 'abc'); my $t; my $q = \($t = $h{k}); $$q = 'z'; print "$h{k} $t\n";
