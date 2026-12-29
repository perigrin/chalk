# ABOUTME: Under `use bytes` a string is its buffer: the wire converts the operand to Bytes, and T2 drops the tag.
# ABOUTME: So a constant is as perl keeps it: "\x{e9}" is one byte, the same character written in UTF-8 source two.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

while ( my $src = <DATA> ) {
    chomp $src;
    # (a string that may have lost its tag on the way: never a wrong count)
    my $stops = $src =~ s/^STOPS //;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    # (E9, for this file is ASCII: the character 0xE9 as UTF-8 source has it)
    print $fh qq{use utf8; use feature "signatures"; no warnings;\n}, $src =~ s/E9/\xc3\xa9/gr, "\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    if ($stops) { like $r->{llvm}{err}, qr/^`use bytes` of a string past ASCII.*: stopped/, "stops: $src"; next }
    is $r->{verdict}, 'SAME', $src or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}perl: $r->{perl}{out}";
}
done_testing;
__DATA__
my $s = "E9"; { use bytes; print length($s), "\n"; } print length($s), "\n";
my $s = "\x{e9}t\x{e9}"; { use bytes; print length($s), "\n"; } print length($s), "\n";
my @s = ("E9", "\x{e9}"); { use bytes; print length($s[0]), length($s[1]), "\n"; } print length($s[0]), length($s[1]), $s[0] eq $s[1] ? "same" : "not", "\n";
my @s = ("\x{e9}", "E9"); { use bytes; print length($s[0]), length($s[1]), "\n"; }
my $s = "\x{e9}\x{100}"; { use bytes; print length($s), "\n"; } print length($s), "\n";
my @s = ("abc", "", undef, 12, 1.5); my @n; { use bytes; @n = map { length($_) } @s; } print join(",", map { $_ // "u" } @n), "\n";
sub f ($c) { use bytes; return length($c) } print f("\x{263a}"), f("a"), f("E9"), f("\x{e9}"), "\n";
my $s = "E9"; my $n = do { use bytes; length($s) }; { no bytes; $n .= length($s) } print "$n\n";
my $s = "\x{e9}"; $s .= "\x{100}"; { use bytes; print length($s), "\n"; }
my $s = "\x{e9}\x{100}"; my $t = substr($s, 0, 1); { use bytes; print length($t), "\n"; }
my $s = "\x{e9}"; utf8::encode($s); { use bytes; print length($s), "\n"; } print length($s), "\n"; utf8::decode($s); { use bytes; print length($s), "\n"; } print length($s), "\n";
my $s = join ",", "E9", "\x{e9}"; my $t = "\x{e9}" x 2; my $u = "E9" x 2; { use bytes; print length($s), length($t), length($u), "\n"; }
STOPS my %h = ("E9" => 1); my ($k) = keys %h; { use bytes; print length($k), "\n"; } print length($k), $h{"\x{e9}"}, "\n";
my $s = chr(0xe9); my $t = chr(0x100); { use bytes; print length($s), length($t), "\n"; }
my $s = "E9a"; my ($t) = split /a/, $s; my $r = reverse $s; { use bytes; print length($t), length($r), "\n"; }
my $s = "E9a"; $s =~ /(.)/; my $t = $1; { use bytes; print length($t), "\n"; }
my $s = "E9"; print "$s" eq "\x{e9}" ? 1 : 0, index("aE9b", "\x{e9}"), ord($s), "\n";
my @k = ("E9a", "\x{e9}a", "\x{100}bc\x{20ac}", "", "ab"); print join(",", map { my $r = reverse $_; join ".", map { ord } split //, $r } @k), "\n";
my $s = "\x{1F600}a\x{e9}"; my $r = reverse $s; { use bytes; print length($r), "\n"; } print length($r), $r eq "\x{e9}a\x{1F600}" ? "y" : "n", "\n";
my $r = reverse "a\x{100}", "E9b"; { use bytes; print length($r), "\n"; } print length($r), ord($r), "\n";
my %h = ("\x{100}" => 1, ab => 2); my @n; { use bytes; @n = map { length($_) } keys %h; } print join(",", @n), "\n";
my ($f, $u) = ("E9a", "\x{e9}a"); my $e = substr($f, 0, 0); my @r = (join($e, $u, $u), join($e, $u, $f), join($f, $u), join($f, $u, $u)); my @n; { use bytes; @n = map { length($_) } @r; } print "@n\n";
STOPS my $x = "E9"; my %h = ($x => 1); my ($k) = keys %h; { use bytes; print length($k), "\n"; }
STOPS my $r = { "E9" => 1 }; for my $k (keys $r->%*) { use bytes; my $n = length($k); push @main::n, $n } print "@main::n\n";
