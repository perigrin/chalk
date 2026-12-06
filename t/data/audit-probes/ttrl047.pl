eval { die "no newline" }; print $@ =~ /^no newline at / ? "at\n" : "other\n";
