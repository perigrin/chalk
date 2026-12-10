my $c = 'ab'; sub g { $_[0] =~ s/a/A/; return $_[0] } my $f = sub { my $r = g($c); "$r $c" }; print $f->(), "\n";
