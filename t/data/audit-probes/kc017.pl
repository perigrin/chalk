my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $r = \$s; { local $_ = $s; s/a/A/; print "$_ "; } print "$s\n";
