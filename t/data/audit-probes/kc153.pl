my $str = ''; my $q = $ENV{CHALK_NO_SUCH} // '+'; $str .= 'a' . $q if defined $q; $str .= $str; print "$str\n";
