my $u; my $n = $ENV{CHALK_NO_SUCH} // 1234; print defined(length $u) ? "d" : "u", length($n), length("é"), "\n";
