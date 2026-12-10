my $x; my $f = sub { $x }; my %h = (k => 'ab'); my $q = \($x = $h{k}); $$q .= 'z'; print $f->(), " $h{k}\n";
