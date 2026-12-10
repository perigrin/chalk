sub f { $_[0] =~ s/a/A/ } my $s = $ENV{CHALK_NO_SUCH} // 'ab'; my $r = \$s; my $x; f($x = $s); print "$x $s\n";
