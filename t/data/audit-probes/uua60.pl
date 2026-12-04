my $x = "0x1A"; { no warnings; print $x + 0, " ", hex($x), " ", oct($x), " ", oct("0b101"), " ", oct("755"), "\n"; }
