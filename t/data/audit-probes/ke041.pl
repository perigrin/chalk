my $c = 'ab'; my $f = sub { my @o = map { $_ .= 'z'; $c } $c; "@o" }; print $f->(), " $c\n";
