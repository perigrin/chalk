package S; sub by { $a <=> $b } sub srt { my @s = sort by @_; "@s" } package main; print S::srt(3, 1, 2), "\n";
