sub done { print "bye\n"; exit 0 } print "a\n"; done() if ($ENV{CHALK_NO_SUCH} // 1); print "b\n";
