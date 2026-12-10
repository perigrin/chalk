our $G; chop($G = $ENV{CHALK_NO_SUCH} // 'ab'); ($G = 'cd') =~ s/c/C/; print "$G\n";
