my $s = $ENV{CHALK_NO_SUCH} // "AZ"; print unpack('H*', $s), " ", pack('H*', '4142'), "\n";
