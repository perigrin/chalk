my @a = ('ab', 'cd'); pos($_) = 1 for @a; print "[", pos($a[1]) // 'u', "]\n";
