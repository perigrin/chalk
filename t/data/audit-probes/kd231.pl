my $x = 'p'; my $f = sub { $x }; my @a = ('ab'); ($x = $a[0]) =~ s/a/A/; print $f->(), " $a[0]\n";
