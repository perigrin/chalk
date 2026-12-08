my $s = $ENV{CHALK_NO_SUCH} // 'abc def'; my $r = \$s; (my $t = $s) =~ s/(\w+)/\u$1/g; print "$s|$t\n";
