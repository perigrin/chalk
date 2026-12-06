package S; sub srt { my @s = sort { $a <=> $b } @_; "@s" } package main; print S::srt(3, 1, 2), "\n";
