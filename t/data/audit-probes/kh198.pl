my @a = ('ab', 'cd'); my @o = map { /./g; pos } @a; print "[@o][", pos($a[0]) // 'u', "]\n";
