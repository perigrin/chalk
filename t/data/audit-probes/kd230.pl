my $x = 'p'; my $f = sub { $x }; my %h = (k => 'ab'); ($x = $h{k}) .= 'z'; print $f->(), " $h{k}\n";
