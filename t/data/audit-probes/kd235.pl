my $x; my $f = sub { $x }; my %h = (k => 'ab'); substr($x = $h{k}, 0, 1, 'Z'); print $f->(), " $h{k}\n";
