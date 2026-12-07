my $lo = $ENV{CHALK_NO_SUCH} // 65; my $hi = $lo; sub mk { join ",", @_ } print mk("x", $lo == $hi ? chr $lo : "r"), "\n";
