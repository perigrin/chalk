my @a = ("\xc3\xa9", "a"); my @o = map { utf8::decode($_); length } @a; print "[@o]", length($a[0]), "\n";
