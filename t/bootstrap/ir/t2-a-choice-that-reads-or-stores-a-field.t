# ABOUTME: A ternary or an if/else in a method whose arms read an element through a field, or store the field:
# ABOUTME: compiled by T2, its value is what perl's is, where it is returned, assigned or the last statement.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::More;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::TapDiff;

# same(NAME, BODY): the method f with that body, of an object with $n 0, 1 and 2.
sub same ( $name, $body ) {
    my ( $fh, $path ) = Chalk::Test::Temp->file('.pl');
    print $fh <<~"P";
        use v5.42; use feature 'class'; no warnings 'experimental::class';
        class L { field \$n :param; field \$at :param; method g () { return 7 } method f () { $body } }
        for my \$k ( 0 .. 2 ) { try { say L->new( n => \$k, at => [ 3, 4, 5 ] )->f // 'undef' } catch (\$e) { print "died \$e" } }
        P
    close $fh;
    my $got = Chalk::CodeGen::Harness::TapDiff->compare( $path, inc => [] );
    return is( $got->{verdict}, 'SAME', $name ) || diag $got->{why};
}

same( 'an element, returned',         'return $n ? $at->[$n] : 7' );
same( 'or a call',                    'return $n ? $at->[$n] : $self->g' );
same( 'as the last statement',        '$n ? $at->[$n] : 7' );
same( 'assigned',                     'my $x = $n ? $at->[ $n - 1 ] : 7; return $x' );
same( 'a store, returned',            'return $n ? ( $n = 5 ) : 7' );
same( 'an assignment operator',       'return $n ? ( $n += 5 ) : $self->g' );
same( 'an if/else as the last',       'if ($n) { $n = 5 } else { $n = 8 }' );
same( 'a store in both, assigned',    'my $x = $n ? ( $n = 5 ) : ( $n = 8 ); return "$x $n"' );
same( 'an increment',                 'my $x = $n ? $n++ : ( $n .= "a" ); return "$x $n"' );
same( 'beside a die',                 'my $x = $n == 1 ? ( $n = 5 ) : $n ? die("no\n") : ( $n -= 8 ); return "$x $n"' );
same( 'beside a return',              'my $x = 0; $x = $n > 1 ? ( $n = 5 ) : return "left"; return "$x $n"' );
same( 'in a list',                    'my @x = $n ? ( 1, $n = 5 ) : ( $n = 8 ); return "@x $n"' );
same( 'a reference, written through', 'my $x = $n ? ( $at = [ 1, 2 ] ) : ( $at = [$n] ); $x->[0] = 9; return "@$at"' );

done_testing;
