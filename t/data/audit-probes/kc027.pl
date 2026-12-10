my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $f = sub { $s }; (my $t = $s) =~ s/a/X/; my $u = $s; $u .= '!'; print "$s $t $u ", $f->(), "\n";
