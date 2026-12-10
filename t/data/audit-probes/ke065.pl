sub g { for my $e (@_) { $e .= 'z'; return "$_[0]" } } my @a = ('ab', 'cd'); print g(@a), " @a\n";
