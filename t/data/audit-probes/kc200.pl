my $y = $ENV{CHALK_NO_SUCH} // 'ab'; my $r = \$y; my $x = $y; $x .= 'z'; my $w; ($w = $y) =~ s/a/A/; print "$x $w $y\n";
