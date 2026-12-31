# ABOUTME: Flow: what a match gives, and what its groups are: by its pattern where it is known to have matched, text or
# ABOUTME: undef where it is not. A call that may run the same match again undoes what a test proved of a group.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::FlowCase qw(wire_of graphs probed);
use Chalk::IR::Analysis::Flow;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# gives($type, $what, $source): the probe of $source is given that. `HAS X` is a probe of X.
my sub gives ( $type, $what, $source ) {
    my $probes = $source =~ s/HAS ([^\s;]+)/main::PROBE(0, $1)/gr;
    my $graphs = graphs( wire_of("use v5.42; no warnings; use feature 'class';\n$probes\n") );
    my $flow   = Chalk::IR::Analysis::Flow->run($graphs);
    my $is     = $flow->joined( map { $_->[0] } probed( $graphs, $flow )->{0}->@* );
    is( $is->text, $type, $what );
    return;
}
my $text = 'my $s = $ARGV[0] // "ab";';

# --- what a match gives
gives( 'Boolean',   'a match',                        "$text my \$is = \$s =~ /a/;\nHAS \$is;" );
gives( 'Boolean',   'one that is negated',            "$text my \$is = \$s !~ /a/;\nHAS \$is;" );
gives( 'Int|Undef', 'one of no group, in a list',     "$text my (\$is) = \$s =~ /a/;\nHAS \$is;" );
gives( 'Str|Undef', 'one with a group, in a list',    "$text my (\$is) = \$s =~ /(a)/;\nHAS \$is;" );
gives( 'Undef',     '... and past its groups',        "$text my (\$one, \$is) = \$s =~ /(a)/;\nHAS \$is;" );
gives( 'Str',       '... each of those of /g',        "$text my \@all = \$s =~ /(a)(b)/g; for my \$is (\@all) {\nHAS \$is;\n}" );
gives( 'Str',       '... each time of one of none',   "$text for my \$is (\$s =~ /a/g) {\nHAS \$is;\n}" );
gives( 'Str|Undef', '... each of some that may lack', "$text for my \$is (\$s =~ /(a)|b/g) {\nHAS \$is;\n}" );
gives( 'Int',       'how often it matched',           "$text my \$n = () = \$s =~ /a/g;\nHAS \$n;" );
gives( 'False|Int', 'a substitution',                 "$text my \$n = \$s =~ s/a/b/;\nHAS \$n;" );
gives( 'Str',       '... with /r',                    "$text my \$t = \$s =~ s/a/b/r;\nHAS \$t;" );
gives( 'Str|Undef', '... with /r, of what may be undef', "my \$u = \$ARGV[0]; my \$t = \$u =~ s/a/b/r;\nHAS \$t;" );
gives( 'Str',       '... of a reference',             "my \$u = [1]; my \$t = \$u =~ s/a/b/r;\nHAS \$t;" );
gives( 'Str',       'a tr with /r, of what may be undef', "my \$u = \$ARGV[0]; my \$t = \$u =~ tr/a/b/r;\nHAS \$t;" );
gives( 'Int',       'a tr',                           "$text my \$n = \$s =~ tr/a/b/;\nHAS \$n;" );
gives( 'Str',       '... with /r',                    "$text my \$t = \$s =~ tr/a/b/r;\nHAS \$t;" );
# (what was put in is text; where nothing was, the copy is what was copied)
gives( 'ArrayRef|Str', 'a copy that is substituted in', "my \$r = \@ARGV ? [] : 'a'; (my \$t = \$r) =~ s/x/y/;\nHAS \$t;" );

# --- the groups of a match that is known to have matched
my sub matched ( $type, $pattern, $group = '$1' ) {
    gives( $type, "$group after $pattern", "$text \$s =~ $pattern or die;\nHAS $group;" );
    return;
}
matched( 'Str',       '/(a)/' );
matched( 'Undef',     '/(a)/',        '$2' );
matched( 'Str|Undef', '/(a)?b/' );
matched( 'Str|Undef', '/(a)|b/' );
matched( 'Str',       '/(a|b)/' );
matched( 'Undef',     '/a/' );
matched( 'Str',       '/a/',          '$&' );
gives( 'Str',       'in the arm of an if',              "$text if (\$s =~ /(a)/) {\nHAS \$1;\n}" );
gives( 'Str|Undef', '... after it',                     "$text if (\$s =~ /(a)/) { print 1 }\nHAS \$1;" );
gives( 'Str',       '... that asks more',               "$text if (\$s =~ /(a)/ && \$1 ne 'b') {\nHAS \$1;\n}" );
gives( 'Str',       '... of the group itself',          "$text if (\$s =~ /(a)?/ && defined \$1) {\nHAS \$1;\n}" );
gives( 'Str',       'in the arm of a ?:',               "$text my \$x = \$s =~ /(a)/ ? \$1 : 'b';\nHAS \$x;" );
gives( 'Str|Undef', '... that is read after it too',    "$text my \$x = \$s =~ /(a)/ ? \$1 : 'b'; print \$x;\nHAS \$1;" );
gives( 'Str',       'a variable of a list, in the arm of an if', "$text if (my (\$x) = \$s =~ /(a)/) {\nHAS \$x;\n}" );
gives( 'Undef',     'a group that no match of the program has', "$text \$s =~ /(a)/; print 'a' =~ /b/;\nHAS \$2;" );
gives( 'Str|Undef', '... that one of them has',         "$text \$s =~ /(a)/; print 'a' =~ /(b)(c)/;\nHAS \$2;" );
gives( 'Str',       'a list that is known to be given', "$text my (\$x) = \$s =~ /(a)/ or die;\nHAS \$x;" );
gives( 'Str|Undef', '... of a group that may lack',     "$text my (\$x) = \$s =~ /(a)?/ or die;\nHAS \$x;" );
gives( 'Str',       '... of /g',                        "$text my (\$x) = \$s =~ /(a)/g or die;\nHAS \$x;" );
gives( 'Str|Undef', '... of its second time',           "$text my (\$y, \$x) = \$s =~ /(a)/g or die;\nHAS \$x;" );
gives( 'ArrayRef',  '... written again since',          "$text my (\$x) = \$s =~ /(a)/ or die; \$x = [];\nHAS \$x;" );
gives( 'Str|Undef', '... but not of an assignment before it', "$text my (\$x) = \$s =~ /(a)/; my (\$y) = \$s =~ /(b)/ or die;\nHAS \$x;" );
gives( 'Str|Undef', 'in the code of an s///e',          "$text my \$x = 1; \$s =~ s/(a)|b/\$x = \$1; 'c'/e;\nHAS \$x;" );

# --- a call that may run the same match again
my $sub = 'sub f ($s, $deep) { $s =~ /(a)|b/ or return 1; defined $1 or return 1;';
gives( 'Str',       'a group after another call',       "sub other { 'b' =~ /(a)|b/ or die; return 1 } $sub other();\nHAS \$1;\nreturn 1 } f('a', 1);" );
gives( 'Str|Undef', '... after the same sub',           "$sub f('b', 0) if \$deep;\nHAS \$1;\nreturn 1 } f('a', 1);" );
gives( 'Str|Undef', '... after one that runs it',       "sub other { f('b', 0); return 1 } $sub other() if \$deep;\nHAS \$1;\nreturn 1 } f('a', 1);" );
gives( 'Str',       '... a sure one is still text',     "sub f (\$s, \$deep) { \$s =~ /(a|b)/ or return 1; f('b', 0) if \$deep;\nHAS \$1;\nreturn 1 } f('a', 1);" );
gives( 'Str',       '... and a copy is what it was',    "$sub my \$x = \$1; f('b', 0) if \$deep;\nHAS \$x;\nreturn 1 } f('a', 1);" );
# --- a block of code in a pattern runs where it is matched
gives( 'Str', 'a variable that it writes', "my \$x = 1; 'ab' =~ /a(?{ \$x .= 'b' })/;\nmain::PROBE(0, \$x);" );
gives( 'Str', '... or may have', "my \$x = 1; my \$n = 'ab' =~ /a(?{ \$x = 'b' })b/;\nmain::PROBE(0, \$x);" );

done_testing;
