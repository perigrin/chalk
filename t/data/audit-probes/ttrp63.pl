format STDOUT_TOP =
HEAD
----
.
format STDOUT =
@<<< @>>>
$main::k, $main::v
.
our ($k, $v) = ("a", 1); write; ($k, $v) = ("b", 22); write;
