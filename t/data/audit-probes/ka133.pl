my $s = $ENV{CHALK_NO_SUCH} // "3abc"; no warnings; print $s + 0, " ", "0x10" + 0, " ", "1e3" + 0, " ", hex("ff"), oct("0x1f"), oct("755"), "\n";
