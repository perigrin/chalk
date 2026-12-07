my $fh = \*STDOUT; print $fh "one\n"; print {$fh} "two\n"; printf {$fh} "%s\n", "three";
