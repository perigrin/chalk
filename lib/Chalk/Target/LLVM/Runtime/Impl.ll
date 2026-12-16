; chalk runtime: Chalk::Impl::ENV
@si_Chalk_Impl_ENV_1 = private unnamed_addr constant [17 x i8] c"Chalk::Impl::ENV\00"
@si_Chalk_Impl_ENV_2 = private unnamed_addr constant [61 x i8] c"Unrecognized parameters for \22Chalk::Impl::ENV\22 constructor: \00"
@si_Chalk_Impl_ENV_3 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_ENV_4 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_ENV_5 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_ENV_6 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_ENV_7 = private unnamed_addr constant [23 x i8] c" at (eval 44) line 4.\0A\00"
define internal %Slot @f_Chalk_Impl_ENV_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %Scalar  ; my $key
  store %Scalar zeroinitializer, %Scalar* %v0.s
  %v0 = getelementptr %Scalar, %Scalar* %v0.s, i32 0, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = load %Slot, %Slot* %v0
  store %Slot %a1, %Slot* %v0
  %v5 = load %Slot, %Slot* %v0
  %v6.s0 = call %Str @t2_slot_str(%Slot %v5)
  %v6.a0 = call i8* @t2_cstr(%Str %v6.s0)
  %v6.r = call i8* @getenv(i8* %v6.a0)
  %v6 = call %Slot @t2_box_cstr(i8* %v6.r)
  %v7 = load i1, i1* @t2_dying
  br i1 %v7, label %unwind1, label %cont2
unwind1:
  %v8 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v8
cont2:
  ret %Slot %v6
}

define internal %Slot @f_Chalk_Impl_ENV_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_ENV_FETCH(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_ENV_new(%Array* %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_hnew()
  %v3 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_ENV_1, i64 0, i64 0), i64 16)
  %v4 = call %Slot @t2_bless(%Slot %v2, %Str %v3)
  %v5 = add i64 0, 1
  %v6 = call %Array* @t2_args_from(%Array* %a0, i64 %v5)
  %v7 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v7, %Array* %v6)
  %v9 = call i64 @t2_hcount(%Slot %v7)
  %v10 = call i1 @t2_truth_i64(i64 %v9)
  br i1 %v10, label %then1, label %else3
then1:
  %v11 = add i64 0, 0
  %v12 = call %Array* @t2_caller(i64 %v11)
  %v13 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v13, %Array* %v12)
  %v15 = add i64 0, 1
  %v16 = call %Slot @t2_aget(%Array* %v13, i64 %v15)
  %v17 = add i64 0, 2
  %v18 = call %Slot @t2_aget(%Array* %v13, i64 %v17)
  %v19 = call %Str @t2_str(i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_ENV_2, i64 0, i64 0), i64 60)
  %v20 = call %Array* @t2_hkeys(%Slot %v7)
  %v21 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_3, i64 0, i64 0), i64 2)
  %v22 = call %Str @t2_join(%Str %v21, %Array* %v20)
  %v23 = call %Str @t2_concat(%Str %v19, %Str %v22)
  %v24 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_ENV_4, i64 0, i64 0), i64 4)
  %v25 = call %Str @t2_concat(%Str %v23, %Str %v24)
  %v26 = call %Str @t2_slot_str(%Slot %v16)
  %v27 = call %Str @t2_concat(%Str %v25, %Str %v26)
  %v28 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_ENV_5, i64 0, i64 0), i64 6)
  %v29 = call %Str @t2_concat(%Str %v27, %Str %v28)
  %v30 = call %Str @t2_slot_str(%Slot %v18)
  %v31 = call %Str @t2_concat(%Str %v29, %Str %v30)
  %v32 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_6, i64 0, i64 0), i64 2)
  %v33 = call %Str @t2_concat(%Str %v31, %Str %v32)
  %v34 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_ENV_7, i64 0, i64 0), i64 22)
  %v35 = call %Str @t2_die_msg(%Str %v33, %Str %v34)
  call void @t2_die_unwind(%Str %v35)
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v37
dead2:
  unreachable
else3:
  br label %join4
join4:
  ret %Slot %v4
}

define internal %Slot @f_Chalk_Impl_ENV_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @f_Chalk_Impl_ENV_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::Hash
@si_Chalk_Impl_Hash_1 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::Hash::%pair\00"
@si_Chalk_Impl_Hash_2 = private unnamed_addr constant [28 x i8] c"Chalk::Impl::Hash::@pending\00"
@si_Chalk_Impl_Hash_3 = private unnamed_addr constant [18 x i8] c"Chalk::Impl::Hash\00"
@si_Chalk_Impl_Hash_4 = private unnamed_addr constant [62 x i8] c"Unrecognized parameters for \22Chalk::Impl::Hash\22 constructor: \00"
@si_Chalk_Impl_Hash_5 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_Hash_6 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_Hash_7 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_Hash_8 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_Hash_9 = private unnamed_addr constant [23 x i8] c" at (eval 44) line 6.\0A\00"
define internal %Slot @f_Chalk_Impl_Hash_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Array* @t2_new_array()
  call void @t2_hassign(%Slot %v4, %Array* %v5)
  %v7 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_2, i64 0, i64 0), i64 27)
  %v8 = call %Slot @t2_hget(%Slot %a0, %Str %v7)
  %v9 = call %Array* @t2_aderef(%Slot %v8)
  %v10 = call %Array* @t2_new_array()
  call void @t2_aassign(%Array* %v9, %Array* %v10)
  %v12 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v12, %Array* %v2)
  %v14 = call %Slot @t2_aref(%Array* %v12)
  %v15 = call %Slot @t2_slot(i8 0, i64 0)
  %v16 = select i1 %v0, %Slot %v14, %Slot %v15
  ret %Slot %v16
}

define internal %Slot @f_Chalk_Impl_Hash_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_Hash_CLEAR(%Slot %a0)
  ret %Slot %r
}

define internal %Slot @f_Chalk_Impl_Hash_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_str(%Slot %a1)
  %v5 = call %Slot @t2_hdelete(%Slot %v3, %Str %v4)
  ret %Slot %v5
}

define internal %Slot @f_Chalk_Impl_Hash_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_Hash_DELETE(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_Hash_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_str(%Slot %a1)
  %v5 = call i1 @t2_hexists(%Slot %v3, %Str %v4)
  %v6 = call %Slot @t2_box_bool(i1 %v5)
  ret %Slot %v6
}

define internal %Slot @f_Chalk_Impl_Hash_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_Hash_EXISTS(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_Hash_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_str(%Slot %a1)
  %v5 = call %Slot @t2_hget(%Slot %v3, %Str %v4)
  ret %Slot %v5
}

define internal %Slot @f_Chalk_Impl_Hash_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_Hash_FETCH(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_Hash_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Array* @t2_hkeys(%Slot %v3)
  %v5 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_2, i64 0, i64 0), i64 27)
  %v6 = call %Slot @t2_hget(%Slot %a0, %Str %v5)
  %v7 = call %Array* @t2_aderef(%Slot %v6)
  %v8 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v8, %Array* %v4)
  call void @t2_aassign(%Array* %v7, %Array* %v8)
  %v11 = call %Slot @t2_ashift(%Array* %v7)
  ret %Slot %v11
}

define internal %Slot @f_Chalk_Impl_Hash_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_Hash_FIRSTKEY(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_Hash_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_2, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Array* @t2_aderef(%Slot %v3)
  %v5 = call %Slot @t2_ashift(%Array* %v4)
  ret %Slot %v5
}

define internal %Slot @f_Chalk_Impl_Hash_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_Hash_NEXTKEY(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_Hash_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Str @t2_slot_str(%Slot %a1)
  call void @t2_hset(%Slot %v4, %Str %v5, %Slot %a2)
  %v7 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v7, %Array* %v2)
  %v9 = call %Slot @t2_aref(%Array* %v7)
  %v10 = call %Slot @t2_slot(i8 0, i64 0)
  %v11 = select i1 %v0, %Slot %v9, %Slot %v10
  ret %Slot %v11
}

define internal %Slot @f_Chalk_Impl_Hash_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 3
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %r = call %Slot @f_Chalk_Impl_Hash_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  ret %Slot %r
}

define internal %Slot @f_Chalk_Impl_Hash_new(%Array* %a0) {
entry0:
  %v0.s = alloca %Scalar  ; my $self
  store %Scalar zeroinitializer, %Scalar* %v0.s
  %v0 = getelementptr %Scalar, %Scalar* %v0.s, i32 0, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Slot @t2_hnew()
  %v4 = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_Impl_Hash_3, i64 0, i64 0), i64 17)
  %v5 = call %Slot @t2_bless(%Slot %v3, %Str %v4)
  %v6 = load %Slot, %Slot* %v0
  store %Slot %v5, %Slot* %v0
  %v8 = call %Slot @t2_hnew()
  %v9 = load %Slot, %Slot* %v0
  %v10 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  call void @t2_hset(%Slot %v9, %Str %v10, %Slot %v8)
  %v12 = call %Array* @t2_new_array()
  %v13 = call %Slot @t2_aref(%Array* %v12)
  %v14 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_2, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v9, %Str %v14, %Slot %v13)
  %v16 = add i64 0, 1
  %v17 = call %Array* @t2_args_from(%Array* %a0, i64 %v16)
  %v18 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v18, %Array* %v17)
  %v20 = call i64 @t2_hcount(%Slot %v18)
  %v21 = call i1 @t2_truth_i64(i64 %v20)
  br i1 %v21, label %then1, label %else3
then1:
  %v22 = add i64 0, 0
  %v23 = call %Array* @t2_caller(i64 %v22)
  %v24 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v24, %Array* %v23)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v24, i64 %v26)
  %v28 = add i64 0, 2
  %v29 = call %Slot @t2_aget(%Array* %v24, i64 %v28)
  %v30 = call %Str @t2_str(i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_Impl_Hash_4, i64 0, i64 0), i64 61)
  %v31 = call %Array* @t2_hkeys(%Slot %v18)
  %v32 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_5, i64 0, i64 0), i64 2)
  %v33 = call %Str @t2_join(%Str %v32, %Array* %v31)
  %v34 = call %Str @t2_concat(%Str %v30, %Str %v33)
  %v35 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Hash_6, i64 0, i64 0), i64 4)
  %v36 = call %Str @t2_concat(%Str %v34, %Str %v35)
  %v37 = call %Str @t2_slot_str(%Slot %v27)
  %v38 = call %Str @t2_concat(%Str %v36, %Str %v37)
  %v39 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Hash_7, i64 0, i64 0), i64 6)
  %v40 = call %Str @t2_concat(%Str %v38, %Str %v39)
  %v41 = call %Str @t2_slot_str(%Slot %v29)
  %v42 = call %Str @t2_concat(%Str %v40, %Str %v41)
  %v43 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_8, i64 0, i64 0), i64 2)
  %v44 = call %Str @t2_concat(%Str %v42, %Str %v43)
  %v45 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_Hash_9, i64 0, i64 0), i64 22)
  %v46 = call %Str @t2_die_msg(%Str %v44, %Str %v45)
  call void @t2_die_unwind(%Str %v46)
  %v48 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v48
dead2:
  unreachable
else3:
  br label %join4
join4:
  %v49 = load %Slot, %Slot* %v0
  ret %Slot %v49
}

define internal %Slot @f_Chalk_Impl_Hash_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @f_Chalk_Impl_Hash_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::INC
@si_Chalk_Impl_INC_1 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::refuse\00"
@si_Chalk_Impl_INC_2 = private unnamed_addr constant [29 x i8] c"chalk: refused at run time: \00"
@si_Chalk_Impl_INC_3 = private unnamed_addr constant [2 x i8] c"\0A\00"
@si_Chalk_Impl_INC_4 = private unnamed_addr constant [31 x i8] c"%INC emptied or assigned whole\00"
@si_Chalk_Impl_INC_5 = private unnamed_addr constant [24 x i8] c"a delete from %INC (of \00"
@si_Chalk_Impl_INC_6 = private unnamed_addr constant [17 x i8] c": a load undone)\00"
@si_Chalk_Impl_INC_7 = private unnamed_addr constant [28 x i8] c"Chalk::Impl::INC::%registry\00"
@si_Chalk_Impl_INC_8 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::$whole\00"
@si_Chalk_Impl_INC_9 = private unnamed_addr constant [9 x i8] c"whether \00"
@si_Chalk_Impl_INC_10 = private unnamed_addr constant [55 x i8] c" is in %INC (a module chalk did not see loaded may be)\00"
@si_Chalk_Impl_INC_11 = private unnamed_addr constant [64 x i8] c"the keys of %INC (which modules perl loaded is not all chalk's)\00"
@si_Chalk_Impl_INC_12 = private unnamed_addr constant [23 x i8] c"a store into %INC (of \00"
@si_Chalk_Impl_INC_13 = private unnamed_addr constant [16 x i8] c": a load faked)\00"
@si_Chalk_Impl_INC_14 = private unnamed_addr constant [17 x i8] c"Chalk::Impl::INC\00"
@si_Chalk_Impl_INC_15 = private unnamed_addr constant [6 x i8] c"whole\00"
@si_Chalk_Impl_INC_16 = private unnamed_addr constant [77 x i8] c"Required parameter 'whole' is missing for \22Chalk::Impl::INC\22 constructor at \00"
@si_Chalk_Impl_INC_17 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_INC_18 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_INC_19 = private unnamed_addr constant [23 x i8] c" at (eval 44) line 4.\0A\00"
@si_Chalk_Impl_INC_20 = private unnamed_addr constant [7 x i8] c"loaded\00"
@si_Chalk_Impl_INC_21 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::INC::$loaded\00"
@si_Chalk_Impl_INC_22 = private unnamed_addr constant [61 x i8] c"Unrecognized parameters for \22Chalk::Impl::INC\22 constructor: \00"
@si_Chalk_Impl_INC_23 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_INC_24 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_INC_25 = private unnamed_addr constant [23 x i8] c" at (eval 44) line 8.\0A\00"
define internal %Slot @f_Chalk_Impl_INC_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_INC_4, i64 0, i64 0), i64 30)
  %v3 = call %Slot @t2_box_str(%Str %v2)
  %v4 = call %Slot @f_Chalk_Impl_INC_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  %v6 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v6
cont2:
  ret %Slot %v4
}

define internal %Slot @f_Chalk_Impl_INC_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_INC_CLEAR(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_INC_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_5, i64 0, i64 0), i64 23)
  %v3 = call %Str @t2_slot_str(%Slot %a1)
  %v4 = call %Str @t2_concat(%Str %v2, %Str %v3)
  %v5 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_6, i64 0, i64 0), i64 16)
  %v6 = call %Str @t2_concat(%Str %v4, %Str %v5)
  %v7 = call %Slot @t2_box_str(%Str %v6)
  %v8 = call %Slot @f_Chalk_Impl_INC_refuse(%Slot %v7)
  %v9 = load i1, i1* @t2_dying
  br i1 %v9, label %unwind1, label %cont2
unwind1:
  %v10 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v10
cont2:
  ret %Slot %v8
}

define internal %Slot @f_Chalk_Impl_INC_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_INC_DELETE(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_INC_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_INC_7, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_str(%Slot %a1)
  %v5 = call i1 @t2_hexists(%Slot %v3, %Str %v4)
  %v6 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_8, i64 0, i64 0), i64 24)
  %v7 = call %Slot @t2_hget(%Slot %a0, %Str %v6)
  br i1 %v5, label %then1, label %else2
then1:
  %v8 = add i1 0, 1
  %v9 = call %Slot @t2_box_bool(i1 %v8)
  %v10 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v10, %Slot %v9)
  %v12 = call %Slot @t2_aref(%Array* %v10)
  %v13 = select i1 %v0, %Slot %v12, %Slot %v9
  br label %join8
else2:
  %v14 = call i1 @t2_truth_slot(%Slot %v7)
  br i1 %v14, label %then3, label %else4
then3:
  %v15 = add i1 0, 0
  %v16 = call %Slot @t2_box_bool(i1 %v15)
  %v17 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v17, %Slot %v16)
  %v19 = call %Slot @t2_aref(%Array* %v17)
  %v20 = select i1 %v0, %Slot %v19, %Slot %v16
  br label %join7
else4:
  %v21 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_INC_9, i64 0, i64 0), i64 8)
  %v22 = call %Str @t2_slot_str(%Slot %a1)
  %v23 = call %Str @t2_concat(%Str %v21, %Str %v22)
  %v24 = call %Str @t2_str(i8* getelementptr ([55 x i8], [55 x i8]* @si_Chalk_Impl_INC_10, i64 0, i64 0), i64 54)
  %v25 = call %Str @t2_concat(%Str %v23, %Str %v24)
  %v26 = call %Slot @t2_box_str(%Str %v25)
  %v27 = call %Slot @f_Chalk_Impl_INC_refuse(%Slot %v26)
  %v28 = load i1, i1* @t2_dying
  br i1 %v28, label %unwind5, label %cont6
unwind5:
  %v29 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v29
cont6:
  %v30 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v30, %Slot %v27)
  %v32 = call %Slot @t2_aref(%Array* %v30)
  %v33 = select i1 %v0, %Slot %v32, %Slot %v27
  br label %join7
join7:
  %v34 = phi %Slot [ %v20, %then3 ], [ %v33, %cont6 ]
  br label %join8
join8:
  %v35 = phi %Slot [ %v13, %then1 ], [ %v34, %join7 ]
  ret %Slot %v35
}

define internal %Slot @f_Chalk_Impl_INC_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_INC_EXISTS(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @f_Chalk_Impl_INC_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %Scalar  ; my $key
  store %Scalar zeroinitializer, %Scalar* %v0.s
  %v0 = getelementptr %Scalar, %Scalar* %v0.s, i32 0, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = load %Slot, %Slot* %v0
  store %Slot %a1, %Slot* %v0
  %v5 = load %Slot, %Slot* %v0
  %v6 = add i1 0, 0
  %v7 = add i1 0, 0
  store i1 %v6, i1* @t2_want
  store i1 %v7, i1* @t2_void
  %v9 = call %Slot @f_Chalk_Impl_INC_EXISTS(%Slot %a0, %Slot %v5)
  %v10 = load i1, i1* @t2_dying
  br i1 %v10, label %unwind1, label %cont2
unwind1:
  %v11 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v11
cont2:
  %v12 = call i1 @t2_truth_slot(%Slot %v9)
  br i1 %v12, label %then3, label %else4
then3:
  %v13 = add i64 0, 1
  %v14 = call %Slot @t2_box_i64(i64 %v13)
  br label %join5
else4:
  %v15 = call %Slot @t2_slot(i8 0, i64 0)
  br label %join5
join5:
  %v16 = phi %Slot [ %v14, %then3 ], [ %v15, %else4 ]
  ret %Slot %v16
}

define internal %Slot @f_Chalk_Impl_INC_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_INC_FETCH(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_INC_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_INC_11, i64 0, i64 0), i64 63)
  %v3 = call %Slot @t2_box_str(%Str %v2)
  %v4 = call %Slot @f_Chalk_Impl_INC_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  %v6 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v6
cont2:
  ret %Slot %v4
}

define internal %Slot @f_Chalk_Impl_INC_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_INC_FIRSTKEY(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_INC_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_INC_11, i64 0, i64 0), i64 63)
  %v3 = call %Slot @t2_box_str(%Str %v2)
  %v4 = call %Slot @f_Chalk_Impl_INC_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  %v6 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v6
cont2:
  ret %Slot %v4
}

define internal %Slot @f_Chalk_Impl_INC_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_INC_NEXTKEY(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_INC_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_INC_12, i64 0, i64 0), i64 22)
  %v3 = call %Str @t2_slot_str(%Slot %a1)
  %v4 = call %Str @t2_concat(%Str %v2, %Str %v3)
  %v5 = call %Str @t2_str(i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_Impl_INC_13, i64 0, i64 0), i64 15)
  %v6 = call %Str @t2_concat(%Str %v4, %Str %v5)
  %v7 = call %Slot @t2_box_str(%Str %v6)
  %v8 = call %Slot @f_Chalk_Impl_INC_refuse(%Slot %v7)
  %v9 = load i1, i1* @t2_dying
  br i1 %v9, label %unwind1, label %cont2
unwind1:
  %v10 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v10
cont2:
  ret %Slot %v8
}

define internal %Slot @f_Chalk_Impl_INC_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 3
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %r = call %Slot @f_Chalk_Impl_INC_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_INC___DEFAULT_1(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Slot @t2_aref(%Array* %v2)
  ret %Slot %v3
}

define internal %Slot @f_Chalk_Impl_INC___DEFAULT_1_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_INC___DEFAULT_1(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_INC___DEFAULT_2(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_INC_21, i64 0, i64 0), i64 25)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Array* @t2_new_array()
  %v6 = add i64 0, 0
  br label %loop1
loop1:
  %v7 = phi %Array* [ %v5, %entry0 ], [ %v7, %body2 ]
  %v8 = phi i64 [ %v6, %entry0 ], [ %v18, %body2 ]
  %v9 = call %Array* @t2_aderef(%Slot %v4)
  %v10 = call i64 @t2_alen(%Array* %v9)
  %v11 = icmp sgt i64 %v10, %v8
  br i1 %v11, label %body2, label %exit3
body2:
  %v12 = call %Slot @t2_aget(%Array* %v9, i64 %v8)
  call void @t2_apush(%Array* %v7, %Slot %v12)
  %v14 = add i1 0, 1
  %v15 = call %Slot @t2_box_bool(i1 %v14)
  call void @t2_apush(%Array* %v7, %Slot %v15)
  %v17 = add i64 0, 1
  %v18 = add i64 %v8, %v17
  br label %loop1
exit3:
  %v19 = call %Array* @t2_new_array()
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v7)
  call void @t2_aappend(%Array* %v19, %Array* %v20)
  %v23 = call %Slot @t2_aref(%Array* %v19)
  %v24 = call i64 @t2_alen(%Array* %v20)
  %v25 = call %Slot @t2_box_i64(i64 %v24)
  %v26 = select i1 %v0, %Slot %v23, %Slot %v25
  ret %Slot %v26
}

define internal %Slot @f_Chalk_Impl_INC___DEFAULT_2_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_INC___DEFAULT_2(%Slot %a0)
  ret %Slot %r
}

define internal %Slot @f_Chalk_Impl_INC_enter(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_INC_7, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = add i1 0, 1
  %v5 = call %Slot @t2_box_bool(i1 %v4)
  %v6 = call %Str @t2_slot_str(%Slot %a1)
  call void @t2_hset(%Slot %v3, %Str %v6, %Slot %v5)
  %v8 = call %Slot @t2_box_bool(i1 %v4)
  ret %Slot %v8
}

define internal %Slot @f_Chalk_Impl_INC_enter_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_INC_enter(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_INC_new(%Array* %a0) {
entry0:
  %v0.s = alloca %Scalar  ; my $self
  store %Scalar zeroinitializer, %Scalar* %v0.s
  %v0 = getelementptr %Scalar, %Scalar* %v0.s, i32 0, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = add i64 0, 0
  %v4 = call %Slot @t2_aget(%Array* %a0, i64 %v3)
  %v5 = add i64 0, 1
  %v6 = call %Array* @t2_args_from(%Array* %a0, i64 %v5)
  %v7 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v7, %Array* %v6)
  %v9 = call %Slot @t2_hnew()
  %v10 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_14, i64 0, i64 0), i64 16)
  %v11 = call %Slot @t2_bless(%Slot %v9, %Str %v10)
  %v12 = load %Slot, %Slot* %v0
  store %Slot %v11, %Slot* %v0
  %v14 = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_INC_15, i64 0, i64 0), i64 5)
  %v15 = call i1 @t2_hexists(%Slot %v7, %Str %v14)
  br i1 %v15, label %then1, label %else2
then1:
  br label %join4
else2:
  %v16 = add i64 0, 0
  %v17 = call %Array* @t2_caller(i64 %v16)
  %v18 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v18, %Array* %v17)
  %v20 = add i64 0, 1
  %v21 = call %Slot @t2_aget(%Array* %v18, i64 %v20)
  %v22 = add i64 0, 2
  %v23 = call %Slot @t2_aget(%Array* %v18, i64 %v22)
  %v24 = call %Str @t2_str(i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_Impl_INC_16, i64 0, i64 0), i64 76)
  %v25 = call %Str @t2_slot_str(%Slot %v21)
  %v26 = call %Str @t2_concat(%Str %v24, %Str %v25)
  %v27 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_17, i64 0, i64 0), i64 6)
  %v28 = call %Str @t2_concat(%Str %v26, %Str %v27)
  %v29 = call %Str @t2_slot_str(%Slot %v23)
  %v30 = call %Str @t2_concat(%Str %v28, %Str %v29)
  %v31 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_18, i64 0, i64 0), i64 2)
  %v32 = call %Str @t2_concat(%Str %v30, %Str %v31)
  %v33 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_INC_19, i64 0, i64 0), i64 22)
  %v34 = call %Str @t2_die_msg(%Str %v32, %Str %v33)
  call void @t2_die_unwind(%Str %v34)
  %v36 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v36
dead3:
  unreachable
join4:
  %v37 = call %Slot @t2_hdelete(%Slot %v7, %Str %v14)
  %v38 = load %Slot, %Slot* %v0
  %v39 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_8, i64 0, i64 0), i64 24)
  call void @t2_hset(%Slot %v38, %Str %v39, %Slot %v37)
  %v41 = load %Slot, %Slot* %v0
  %v42 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_20, i64 0, i64 0), i64 6)
  %v43 = call i1 @t2_hexists(%Slot %v7, %Str %v42)
  br i1 %v43, label %then5, label %else6
then5:
  %v44 = call %Slot @t2_hdelete(%Slot %v7, %Str %v42)
  br label %join9
else6:
  %v45 = call %Slot @f_Chalk_Impl_INC___DEFAULT_1(%Slot %v41)
  %v46 = load i1, i1* @t2_dying
  br i1 %v46, label %unwind7, label %cont8
unwind7:
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v47
cont8:
  br label %join9
join9:
  %v48 = phi %Slot [ %v44, %then5 ], [ %v45, %cont8 ]
  %v49 = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_INC_21, i64 0, i64 0), i64 25)
  call void @t2_hset(%Slot %v38, %Str %v49, %Slot %v48)
  %v51 = load %Slot, %Slot* %v0
  %v52 = add i1 0, 1
  %v53 = add i1 0, 0
  store i1 %v52, i1* @t2_want
  store i1 %v53, i1* @t2_void
  %v55 = call %Slot @f_Chalk_Impl_INC___DEFAULT_2(%Slot %v51)
  %v56 = load i1, i1* @t2_dying
  br i1 %v56, label %unwind10, label %cont11
unwind10:
  %v57 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v57
cont11:
  %v58 = call %Slot @t2_hnew()
  %v59 = call %Array* @t2_new_array()
  %v60 = call %Array* @t2_aderef(%Slot %v55)
  call void @t2_aappend(%Array* %v59, %Array* %v60)
  call void @t2_hfroma(%Slot %v58, %Array* %v59)
  %v63 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_INC_7, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v38, %Str %v63, %Slot %v58)
  %v65 = call i64 @t2_hcount(%Slot %v7)
  %v66 = call i1 @t2_truth_i64(i64 %v65)
  br i1 %v66, label %then12, label %else14
then12:
  %v67 = add i64 0, 0
  %v68 = call %Array* @t2_caller(i64 %v67)
  %v69 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v69, %Array* %v68)
  %v71 = add i64 0, 1
  %v72 = call %Slot @t2_aget(%Array* %v69, i64 %v71)
  %v73 = add i64 0, 2
  %v74 = call %Slot @t2_aget(%Array* %v69, i64 %v73)
  %v75 = call %Str @t2_str(i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_INC_22, i64 0, i64 0), i64 60)
  %v76 = call %Array* @t2_hkeys(%Slot %v7)
  %v77 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_23, i64 0, i64 0), i64 2)
  %v78 = call %Str @t2_join(%Str %v77, %Array* %v76)
  %v79 = call %Str @t2_concat(%Str %v75, %Str %v78)
  %v80 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INC_24, i64 0, i64 0), i64 4)
  %v81 = call %Str @t2_concat(%Str %v79, %Str %v80)
  %v82 = call %Str @t2_slot_str(%Slot %v72)
  %v83 = call %Str @t2_concat(%Str %v81, %Str %v82)
  %v84 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_17, i64 0, i64 0), i64 6)
  %v85 = call %Str @t2_concat(%Str %v83, %Str %v84)
  %v86 = call %Str @t2_slot_str(%Slot %v74)
  %v87 = call %Str @t2_concat(%Str %v85, %Str %v86)
  %v88 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_18, i64 0, i64 0), i64 2)
  %v89 = call %Str @t2_concat(%Str %v87, %Str %v88)
  %v90 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_INC_25, i64 0, i64 0), i64 22)
  %v91 = call %Str @t2_die_msg(%Str %v89, %Str %v90)
  call void @t2_die_unwind(%Str %v91)
  %v93 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v93
dead13:
  unreachable
else14:
  br label %join15
join15:
  %v94 = load %Slot, %Slot* %v0
  ret %Slot %v94
}

define internal %Slot @f_Chalk_Impl_INC_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @f_Chalk_Impl_INC_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_INC_refuse(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_INC_2, i64 0, i64 0), i64 28)
  %v3 = call %Str @t2_slot_str(%Slot %a0)
  %v4 = call %Str @t2_concat(%Str %v2, %Str %v3)
  %v5 = call %Str @t2_str(i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_INC_3, i64 0, i64 0), i64 1)
  %v6 = call %Str @t2_concat(%Str %v4, %Str %v5)
  call void @t2_eprint(%Str %v6)
  %v8 = add i64 0, 1
  %v9 = add i64 0, 255
  call void @t2_exit(i64 %v9)
  unreachable
dead1:
  unreachable
}

define internal %Slot @f_Chalk_Impl_INC_refuse_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 0, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_1, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_INC_refuse(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::INPUT_RECORD_SEPARATOR
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_1 = private unnamed_addr constant [36 x i8] c"Chalk::Impl::INPUT_RECORD_SEPARATOR\00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_2 = private unnamed_addr constant [80 x i8] c"Unrecognized parameters for \22Chalk::Impl::INPUT_RECORD_SEPARATOR\22 constructor: \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7 = private unnamed_addr constant [23 x i8] c" at (eval 44) line 4.\0A\00"
define internal %Slot @f_Chalk_Impl_INPUT_RECORD_SEPARATOR_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_rs_get()
  %v3 = load i1, i1* @t2_dying
  br i1 %v3, label %unwind1, label %cont2
unwind1:
  %v4 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v4
cont2:
  ret %Slot %v2
}

define internal %Slot @f_Chalk_Impl_INPUT_RECORD_SEPARATOR_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_INPUT_RECORD_SEPARATOR_FETCH(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_INPUT_RECORD_SEPARATOR_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %Scalar  ; my $value
  store %Scalar zeroinitializer, %Scalar* %v0.s
  %v0 = getelementptr %Scalar, %Scalar* %v0.s, i32 0, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  %v4 = load %Slot, %Slot* %v0
  store %Slot %a1, %Slot* %v0
  %v6 = load %Slot, %Slot* %v0
  call void @t2_rs_set(%Slot %v6)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  %v8 = load i1, i1* @t2_dying
  br i1 %v8, label %unwind1, label %cont2
unwind1:
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v9
cont2:
  %v10 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v10, %Array* %v3)
  %v12 = call %Slot @t2_aref(%Array* %v10)
  %v13 = call %Slot @t2_slot(i8 0, i64 0)
  %v14 = select i1 %v1, %Slot %v12, %Slot %v13
  ret %Slot %v14
}

define internal %Slot @f_Chalk_Impl_INPUT_RECORD_SEPARATOR_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_INPUT_RECORD_SEPARATOR_STORE(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @f_Chalk_Impl_INPUT_RECORD_SEPARATOR_new(%Array* %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_hnew()
  %v3 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_1, i64 0, i64 0), i64 35)
  %v4 = call %Slot @t2_bless(%Slot %v2, %Str %v3)
  %v5 = add i64 0, 1
  %v6 = call %Array* @t2_args_from(%Array* %a0, i64 %v5)
  %v7 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v7, %Array* %v6)
  %v9 = call i64 @t2_hcount(%Slot %v7)
  %v10 = call i1 @t2_truth_i64(i64 %v9)
  br i1 %v10, label %then1, label %else3
then1:
  %v11 = add i64 0, 0
  %v12 = call %Array* @t2_caller(i64 %v11)
  %v13 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v13, %Array* %v12)
  %v15 = add i64 0, 1
  %v16 = call %Slot @t2_aget(%Array* %v13, i64 %v15)
  %v17 = add i64 0, 2
  %v18 = call %Slot @t2_aget(%Array* %v13, i64 %v17)
  %v19 = call %Str @t2_str(i8* getelementptr ([80 x i8], [80 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_2, i64 0, i64 0), i64 79)
  %v20 = call %Array* @t2_hkeys(%Slot %v7)
  %v21 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3, i64 0, i64 0), i64 2)
  %v22 = call %Str @t2_join(%Str %v21, %Array* %v20)
  %v23 = call %Str @t2_concat(%Str %v19, %Str %v22)
  %v24 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4, i64 0, i64 0), i64 4)
  %v25 = call %Str @t2_concat(%Str %v23, %Str %v24)
  %v26 = call %Str @t2_slot_str(%Slot %v16)
  %v27 = call %Str @t2_concat(%Str %v25, %Str %v26)
  %v28 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5, i64 0, i64 0), i64 6)
  %v29 = call %Str @t2_concat(%Str %v27, %Str %v28)
  %v30 = call %Str @t2_slot_str(%Slot %v18)
  %v31 = call %Str @t2_concat(%Str %v29, %Str %v30)
  %v32 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6, i64 0, i64 0), i64 2)
  %v33 = call %Str @t2_concat(%Str %v31, %Str %v32)
  %v34 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7, i64 0, i64 0), i64 22)
  %v35 = call %Str @t2_die_msg(%Str %v33, %Str %v34)
  call void @t2_die_unwind(%Str %v35)
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v37
dead2:
  unreachable
else3:
  br label %join4
join4:
  ret %Slot %v4
}

define internal %Slot @f_Chalk_Impl_INPUT_RECORD_SEPARATOR_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @f_Chalk_Impl_INPUT_RECORD_SEPARATOR_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::OS_ERROR
@si_Chalk_Impl_OS_ERROR_1 = private unnamed_addr constant [22 x i8] c"Chalk::Impl::OS_ERROR\00"
@si_Chalk_Impl_OS_ERROR_2 = private unnamed_addr constant [66 x i8] c"Unrecognized parameters for \22Chalk::Impl::OS_ERROR\22 constructor: \00"
@si_Chalk_Impl_OS_ERROR_3 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_OS_ERROR_4 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_OS_ERROR_5 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_OS_ERROR_6 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_OS_ERROR_7 = private unnamed_addr constant [23 x i8] c" at (eval 44) line 4.\0A\00"
define internal %Slot @f_Chalk_Impl_OS_ERROR_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_errno_str()
  %v3 = load i1, i1* @t2_dying
  br i1 %v3, label %unwind1, label %cont2
unwind1:
  %v4 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v4
cont2:
  ret %Slot %v2
}

define internal %Slot @f_Chalk_Impl_OS_ERROR_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_OS_ERROR_FETCH(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_OS_ERROR_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %Scalar  ; my $value
  store %Scalar zeroinitializer, %Scalar* %v0.s
  %v0 = getelementptr %Scalar, %Scalar* %v0.s, i32 0, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  %v4 = load %Slot, %Slot* %v0
  store %Slot %a1, %Slot* %v0
  %v6 = load %Slot, %Slot* %v0
  %v7 = call i64 @t2_slot_i64(%Slot %v6)
  %v8.a0 = trunc i64 %v7 to i32
  call void @t2_set_errno(i32 %v8.a0)
  %v8 = call %Slot @t2_slot(i8 0, i64 0)
  %v9 = load i1, i1* @t2_dying
  br i1 %v9, label %unwind1, label %cont2
unwind1:
  %v10 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v10
cont2:
  %v11 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v11, %Array* %v3)
  %v13 = call %Slot @t2_aref(%Array* %v11)
  %v14 = call %Slot @t2_slot(i8 0, i64 0)
  %v15 = select i1 %v1, %Slot %v13, %Slot %v14
  ret %Slot %v15
}

define internal %Slot @f_Chalk_Impl_OS_ERROR_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_OS_ERROR_STORE(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @f_Chalk_Impl_OS_ERROR_new(%Array* %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_hnew()
  %v3 = call %Str @t2_str(i8* getelementptr ([22 x i8], [22 x i8]* @si_Chalk_Impl_OS_ERROR_1, i64 0, i64 0), i64 21)
  %v4 = call %Slot @t2_bless(%Slot %v2, %Str %v3)
  %v5 = add i64 0, 1
  %v6 = call %Array* @t2_args_from(%Array* %a0, i64 %v5)
  %v7 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v7, %Array* %v6)
  %v9 = call i64 @t2_hcount(%Slot %v7)
  %v10 = call i1 @t2_truth_i64(i64 %v9)
  br i1 %v10, label %then1, label %else3
then1:
  %v11 = add i64 0, 0
  %v12 = call %Array* @t2_caller(i64 %v11)
  %v13 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v13, %Array* %v12)
  %v15 = add i64 0, 1
  %v16 = call %Slot @t2_aget(%Array* %v13, i64 %v15)
  %v17 = add i64 0, 2
  %v18 = call %Slot @t2_aget(%Array* %v13, i64 %v17)
  %v19 = call %Str @t2_str(i8* getelementptr ([66 x i8], [66 x i8]* @si_Chalk_Impl_OS_ERROR_2, i64 0, i64 0), i64 65)
  %v20 = call %Array* @t2_hkeys(%Slot %v7)
  %v21 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_3, i64 0, i64 0), i64 2)
  %v22 = call %Str @t2_join(%Str %v21, %Array* %v20)
  %v23 = call %Str @t2_concat(%Str %v19, %Str %v22)
  %v24 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_OS_ERROR_4, i64 0, i64 0), i64 4)
  %v25 = call %Str @t2_concat(%Str %v23, %Str %v24)
  %v26 = call %Str @t2_slot_str(%Slot %v16)
  %v27 = call %Str @t2_concat(%Str %v25, %Str %v26)
  %v28 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_OS_ERROR_5, i64 0, i64 0), i64 6)
  %v29 = call %Str @t2_concat(%Str %v27, %Str %v28)
  %v30 = call %Str @t2_slot_str(%Slot %v18)
  %v31 = call %Str @t2_concat(%Str %v29, %Str %v30)
  %v32 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_6, i64 0, i64 0), i64 2)
  %v33 = call %Str @t2_concat(%Str %v31, %Str %v32)
  %v34 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_OS_ERROR_7, i64 0, i64 0), i64 22)
  %v35 = call %Str @t2_die_msg(%Str %v33, %Str %v34)
  call void @t2_die_unwind(%Str %v35)
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v37
dead2:
  unreachable
else3:
  br label %join4
join4:
  ret %Slot %v4
}

define internal %Slot @f_Chalk_Impl_OS_ERROR_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @f_Chalk_Impl_OS_ERROR_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::PROCESS_ID
@si_Chalk_Impl_PROCESS_ID_1 = private unnamed_addr constant [33 x i8] c"Chalk::Impl::PROCESS_ID::$stored\00"
@si_Chalk_Impl_PROCESS_ID_2 = private unnamed_addr constant [36 x i8] c"Chalk::Impl::PROCESS_ID::$is_stored\00"
@si_Chalk_Impl_PROCESS_ID_3 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::PROCESS_ID\00"
@si_Chalk_Impl_PROCESS_ID_4 = private unnamed_addr constant [68 x i8] c"Unrecognized parameters for \22Chalk::Impl::PROCESS_ID\22 constructor: \00"
@si_Chalk_Impl_PROCESS_ID_5 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_PROCESS_ID_6 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_PROCESS_ID_7 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_PROCESS_ID_8 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_PROCESS_ID_9 = private unnamed_addr constant [23 x i8] c" at (eval 44) line 6.\0A\00"
define internal %Slot @f_Chalk_Impl_PROCESS_ID_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_PROCESS_ID_1, i64 0, i64 0), i64 32)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_PROCESS_ID_2, i64 0, i64 0), i64 35)
  %v5 = call %Slot @t2_hget(%Slot %a0, %Str %v4)
  %v6 = call i1 @t2_truth_slot(%Slot %v5)
  br i1 %v6, label %then1, label %else2
then1:
  %v7 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v7, %Slot %v3)
  %v9 = call %Slot @t2_aref(%Array* %v7)
  %v10 = select i1 %v0, %Slot %v9, %Slot %v3
  br label %join5
else2:
  %v11.r = call i32 @getpid()
  %v11.x = sext i32 %v11.r to i64
  %v11 = call %Slot @t2_box_i64(i64 %v11.x)
  %v12 = load i1, i1* @t2_dying
  br i1 %v12, label %unwind3, label %cont4
unwind3:
  %v13 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v13
cont4:
  br label %join5
join5:
  %v14 = phi %Slot [ %v10, %then1 ], [ %v11, %cont4 ]
  ret %Slot %v14
}

define internal %Slot @f_Chalk_Impl_PROCESS_ID_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_PROCESS_ID_FETCH(%Slot %a0)
  ret %Slot %r
}

define internal %Slot @f_Chalk_Impl_PROCESS_ID_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Str @t2_str(i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_PROCESS_ID_1, i64 0, i64 0), i64 32)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Str @t2_str(i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_PROCESS_ID_1, i64 0, i64 0), i64 32)
  call void @t2_hset(%Slot %a0, %Str %v5, %Slot %a1)
  %v7 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_PROCESS_ID_2, i64 0, i64 0), i64 35)
  %v8 = call %Slot @t2_hget(%Slot %a0, %Str %v7)
  %v9 = add i1 0, 1
  %v10 = call %Slot @t2_box_bool(i1 %v9)
  %v11 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_PROCESS_ID_2, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %a0, %Str %v11, %Slot %v10)
  %v13 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v13, %Array* %v2)
  %v15 = call %Slot @t2_aref(%Array* %v13)
  %v16 = call %Slot @t2_slot(i8 0, i64 0)
  %v17 = select i1 %v0, %Slot %v15, %Slot %v16
  ret %Slot %v17
}

define internal %Slot @f_Chalk_Impl_PROCESS_ID_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_PROCESS_ID_STORE(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @f_Chalk_Impl_PROCESS_ID___DEFAULT_1(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @f_Chalk_Impl_PROCESS_ID___DEFAULT_1_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_PROCESS_ID___DEFAULT_1(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_PROCESS_ID_new(%Array* %a0) {
entry0:
  %v0.s = alloca %Scalar  ; my $self
  store %Scalar zeroinitializer, %Scalar* %v0.s
  %v0 = getelementptr %Scalar, %Scalar* %v0.s, i32 0, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = add i64 0, 0
  %v4 = call %Slot @t2_aget(%Array* %a0, i64 %v3)
  %v5 = add i64 0, 1
  %v6 = call %Array* @t2_args_from(%Array* %a0, i64 %v5)
  %v7 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v7, %Array* %v6)
  %v9 = call %Slot @t2_hnew()
  %v10 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_PROCESS_ID_3, i64 0, i64 0), i64 23)
  %v11 = call %Slot @t2_bless(%Slot %v9, %Str %v10)
  %v12 = load %Slot, %Slot* %v0
  store %Slot %v11, %Slot* %v0
  %v14 = load %Slot, %Slot* %v0
  %v15 = call %Slot @t2_slot(i8 0, i64 0)
  %v16 = call %Str @t2_str(i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_PROCESS_ID_1, i64 0, i64 0), i64 32)
  call void @t2_hset(%Slot %v14, %Str %v16, %Slot %v15)
  %v18 = load %Slot, %Slot* %v0
  %v19 = call %Slot @f_Chalk_Impl_PROCESS_ID___DEFAULT_1(%Slot %v18)
  %v20 = load i1, i1* @t2_dying
  br i1 %v20, label %unwind1, label %cont2
unwind1:
  %v21 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v21
cont2:
  %v22 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_PROCESS_ID_2, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %v14, %Str %v22, %Slot %v19)
  %v24 = call i64 @t2_hcount(%Slot %v7)
  %v25 = call i1 @t2_truth_i64(i64 %v24)
  br i1 %v25, label %then3, label %else5
then3:
  %v26 = add i64 0, 0
  %v27 = call %Array* @t2_caller(i64 %v26)
  %v28 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v28, %Array* %v27)
  %v30 = add i64 0, 1
  %v31 = call %Slot @t2_aget(%Array* %v28, i64 %v30)
  %v32 = add i64 0, 2
  %v33 = call %Slot @t2_aget(%Array* %v28, i64 %v32)
  %v34 = call %Str @t2_str(i8* getelementptr ([68 x i8], [68 x i8]* @si_Chalk_Impl_PROCESS_ID_4, i64 0, i64 0), i64 67)
  %v35 = call %Array* @t2_hkeys(%Slot %v7)
  %v36 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_5, i64 0, i64 0), i64 2)
  %v37 = call %Str @t2_join(%Str %v36, %Array* %v35)
  %v38 = call %Str @t2_concat(%Str %v34, %Str %v37)
  %v39 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_PROCESS_ID_6, i64 0, i64 0), i64 4)
  %v40 = call %Str @t2_concat(%Str %v38, %Str %v39)
  %v41 = call %Str @t2_slot_str(%Slot %v31)
  %v42 = call %Str @t2_concat(%Str %v40, %Str %v41)
  %v43 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_PROCESS_ID_7, i64 0, i64 0), i64 6)
  %v44 = call %Str @t2_concat(%Str %v42, %Str %v43)
  %v45 = call %Str @t2_slot_str(%Slot %v33)
  %v46 = call %Str @t2_concat(%Str %v44, %Str %v45)
  %v47 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_8, i64 0, i64 0), i64 2)
  %v48 = call %Str @t2_concat(%Str %v46, %Str %v47)
  %v49 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_PROCESS_ID_9, i64 0, i64 0), i64 22)
  %v50 = call %Str @t2_die_msg(%Str %v48, %Str %v49)
  call void @t2_die_unwind(%Str %v50)
  %v52 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v52
dead4:
  unreachable
else5:
  br label %join6
join6:
  %v53 = load %Slot, %Slot* %v0
  ret %Slot %v53
}

define internal %Slot @f_Chalk_Impl_PROCESS_ID_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @f_Chalk_Impl_PROCESS_ID_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::REAL_USER_ID
@si_Chalk_Impl_REAL_USER_ID_1 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::REAL_USER_ID\00"
@si_Chalk_Impl_REAL_USER_ID_2 = private unnamed_addr constant [70 x i8] c"Unrecognized parameters for \22Chalk::Impl::REAL_USER_ID\22 constructor: \00"
@si_Chalk_Impl_REAL_USER_ID_3 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_REAL_USER_ID_4 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_REAL_USER_ID_5 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_REAL_USER_ID_6 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_REAL_USER_ID_7 = private unnamed_addr constant [23 x i8] c" at (eval 44) line 4.\0A\00"
define internal %Slot @f_Chalk_Impl_REAL_USER_ID_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2.r = call i32 @getuid()
  %v2.x = zext i32 %v2.r to i64
  %v2 = call %Slot @t2_box_i64(i64 %v2.x)
  %v3 = load i1, i1* @t2_dying
  br i1 %v3, label %unwind1, label %cont2
unwind1:
  %v4 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v4
cont2:
  ret %Slot %v2
}

define internal %Slot @f_Chalk_Impl_REAL_USER_ID_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_REAL_USER_ID_FETCH(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_REAL_USER_ID_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %Scalar  ; my $value
  store %Scalar zeroinitializer, %Scalar* %v0.s
  %v0 = getelementptr %Scalar, %Scalar* %v0.s, i32 0, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  %v4 = load %Slot, %Slot* %v0
  store %Slot %a1, %Slot* %v0
  %v6 = load %Slot, %Slot* %v0
  %v7 = call i64 @t2_slot_i64(%Slot %v6)
  %v8 = add i64 0, -1
  %v9.a0 = trunc i64 %v7 to i32
  %v9.a1 = trunc i64 %v8 to i32
  %v9.r = call i32 @setreuid(i32 %v9.a0, i32 %v9.a1)
  %v9.x = sext i32 %v9.r to i64
  %v9 = call %Slot @t2_box_i64(i64 %v9.x)
  %v10 = load i1, i1* @t2_dying
  br i1 %v10, label %unwind1, label %cont2
unwind1:
  %v11 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v11
cont2:
  %v12 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v12, %Array* %v3)
  %v14 = call %Slot @t2_aref(%Array* %v12)
  %v15 = call %Slot @t2_slot(i8 0, i64 0)
  %v16 = select i1 %v1, %Slot %v14, %Slot %v15
  ret %Slot %v16
}

define internal %Slot @f_Chalk_Impl_REAL_USER_ID_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_REAL_USER_ID_STORE(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @f_Chalk_Impl_REAL_USER_ID_new(%Array* %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_hnew()
  %v3 = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_REAL_USER_ID_1, i64 0, i64 0), i64 25)
  %v4 = call %Slot @t2_bless(%Slot %v2, %Str %v3)
  %v5 = add i64 0, 1
  %v6 = call %Array* @t2_args_from(%Array* %a0, i64 %v5)
  %v7 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v7, %Array* %v6)
  %v9 = call i64 @t2_hcount(%Slot %v7)
  %v10 = call i1 @t2_truth_i64(i64 %v9)
  br i1 %v10, label %then1, label %else3
then1:
  %v11 = add i64 0, 0
  %v12 = call %Array* @t2_caller(i64 %v11)
  %v13 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v13, %Array* %v12)
  %v15 = add i64 0, 1
  %v16 = call %Slot @t2_aget(%Array* %v13, i64 %v15)
  %v17 = add i64 0, 2
  %v18 = call %Slot @t2_aget(%Array* %v13, i64 %v17)
  %v19 = call %Str @t2_str(i8* getelementptr ([70 x i8], [70 x i8]* @si_Chalk_Impl_REAL_USER_ID_2, i64 0, i64 0), i64 69)
  %v20 = call %Array* @t2_hkeys(%Slot %v7)
  %v21 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_3, i64 0, i64 0), i64 2)
  %v22 = call %Str @t2_join(%Str %v21, %Array* %v20)
  %v23 = call %Str @t2_concat(%Str %v19, %Str %v22)
  %v24 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_REAL_USER_ID_4, i64 0, i64 0), i64 4)
  %v25 = call %Str @t2_concat(%Str %v23, %Str %v24)
  %v26 = call %Str @t2_slot_str(%Slot %v16)
  %v27 = call %Str @t2_concat(%Str %v25, %Str %v26)
  %v28 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_REAL_USER_ID_5, i64 0, i64 0), i64 6)
  %v29 = call %Str @t2_concat(%Str %v27, %Str %v28)
  %v30 = call %Str @t2_slot_str(%Slot %v18)
  %v31 = call %Str @t2_concat(%Str %v29, %Str %v30)
  %v32 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_6, i64 0, i64 0), i64 2)
  %v33 = call %Str @t2_concat(%Str %v31, %Str %v32)
  %v34 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_REAL_USER_ID_7, i64 0, i64 0), i64 22)
  %v35 = call %Str @t2_die_msg(%Str %v33, %Str %v34)
  call void @t2_die_unwind(%Str %v35)
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v37
dead2:
  unreachable
else3:
  br label %join4
join4:
  ret %Slot %v4
}

define internal %Slot @f_Chalk_Impl_REAL_USER_ID_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @f_Chalk_Impl_REAL_USER_ID_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::SIG
@si_Chalk_Impl_SIG_1 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::SIG::refuse\00"
@si_Chalk_Impl_SIG_2 = private unnamed_addr constant [29 x i8] c"chalk: refused at run time: \00"
@si_Chalk_Impl_SIG_3 = private unnamed_addr constant [2 x i8] c"\0A\00"
@si_Chalk_Impl_SIG_4 = private unnamed_addr constant [31 x i8] c"%SIG emptied or assigned whole\00"
@si_Chalk_Impl_SIG_5 = private unnamed_addr constant [27 x i8] c"Chalk::Impl::SIG::%handler\00"
@si_Chalk_Impl_SIG_6 = private unnamed_addr constant [9 x i8] c"__WARN__\00"
@si_Chalk_Impl_SIG_7 = private unnamed_addr constant [8 x i8] c"__DIE__\00"
@si_Chalk_Impl_SIG_8 = private unnamed_addr constant [25 x i8] c"an exists of the signal \00"
@si_Chalk_Impl_SIG_9 = private unnamed_addr constant [51 x i8] c" in %SIG (which signals there are is the system's)\00"
@si_Chalk_Impl_SIG_10 = private unnamed_addr constant [59 x i8] c"the keys of %SIG (which signals there are is the system's)\00"
@si_Chalk_Impl_SIG_11 = private unnamed_addr constant [17 x i8] c"Chalk::Impl::SIG\00"
@si_Chalk_Impl_SIG_12 = private unnamed_addr constant [61 x i8] c"Unrecognized parameters for \22Chalk::Impl::SIG\22 constructor: \00"
@si_Chalk_Impl_SIG_13 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_SIG_14 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_SIG_15 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_SIG_16 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_SIG_17 = private unnamed_addr constant [23 x i8] c" at (eval 44) line 5.\0A\00"
define internal %Slot @f_Chalk_Impl_SIG_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_SIG_4, i64 0, i64 0), i64 30)
  %v3 = call %Slot @t2_box_str(%Str %v2)
  %v4 = call %Slot @f_Chalk_Impl_SIG_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  %v6 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v6
cont2:
  ret %Slot %v4
}

define internal %Slot @f_Chalk_Impl_SIG_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_SIG_CLEAR(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_SIG_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_5, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_str(%Slot %a1)
  %v5 = call %Slot @t2_hdelete(%Slot %v3, %Str %v4)
  ret %Slot %v5
}

define internal %Slot @f_Chalk_Impl_SIG_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_SIG_DELETE(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_SIG_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_5, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_str(%Slot %a1)
  %v5 = call i1 @t2_hexists(%Slot %v3, %Str %v4)
  br i1 %v5, label %then1, label %else2
then1:
  %v6 = add i1 0, 1
  %v7 = call %Slot @t2_box_bool(i1 %v6)
  %v8 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v8, %Slot %v7)
  %v10 = call %Slot @t2_aref(%Array* %v8)
  %v11 = select i1 %v0, %Slot %v10, %Slot %v7
  br label %join11
else2:
  %v12 = call %Str @t2_slot_str(%Slot %a1)
  %v13 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_SIG_6, i64 0, i64 0), i64 8)
  %v14 = call i64 @t2_strcmp(%Str %v12, %Str %v13)
  %v15 = add i64 0, 0
  %v16 = icmp eq i64 %v14, %v15
  br i1 %v16, label %then3, label %else4
then3:
  br label %join5
else4:
  %v17 = call %Str @t2_slot_str(%Slot %a1)
  %v18 = call %Str @t2_str(i8* getelementptr ([8 x i8], [8 x i8]* @si_Chalk_Impl_SIG_7, i64 0, i64 0), i64 7)
  %v19 = call i64 @t2_strcmp(%Str %v17, %Str %v18)
  %v20 = add i64 0, 0
  %v21 = icmp eq i64 %v19, %v20
  br label %join5
join5:
  %v22 = phi i1 [ %v16, %then3 ], [ %v21, %else4 ]
  br i1 %v22, label %then6, label %else7
then6:
  %v23 = add i1 0, 0
  %v24 = call %Slot @t2_box_bool(i1 %v23)
  %v25 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v25, %Slot %v24)
  %v27 = call %Slot @t2_aref(%Array* %v25)
  %v28 = select i1 %v0, %Slot %v27, %Slot %v24
  br label %join10
else7:
  %v29 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_8, i64 0, i64 0), i64 24)
  %v30 = call %Str @t2_slot_str(%Slot %a1)
  %v31 = call %Str @t2_concat(%Str %v29, %Str %v30)
  %v32 = call %Str @t2_str(i8* getelementptr ([51 x i8], [51 x i8]* @si_Chalk_Impl_SIG_9, i64 0, i64 0), i64 50)
  %v33 = call %Str @t2_concat(%Str %v31, %Str %v32)
  %v34 = call %Slot @t2_box_str(%Str %v33)
  %v35 = call %Slot @f_Chalk_Impl_SIG_refuse(%Slot %v34)
  %v36 = load i1, i1* @t2_dying
  br i1 %v36, label %unwind8, label %cont9
unwind8:
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v37
cont9:
  %v38 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v38, %Slot %v35)
  %v40 = call %Slot @t2_aref(%Array* %v38)
  %v41 = select i1 %v0, %Slot %v40, %Slot %v35
  br label %join10
join10:
  %v42 = phi %Slot [ %v28, %then6 ], [ %v41, %cont9 ]
  br label %join11
join11:
  %v43 = phi %Slot [ %v11, %then1 ], [ %v42, %join10 ]
  ret %Slot %v43
}

define internal %Slot @f_Chalk_Impl_SIG_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_SIG_EXISTS(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @f_Chalk_Impl_SIG_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_5, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_str(%Slot %a1)
  %v5 = call %Slot @t2_hget(%Slot %v3, %Str %v4)
  ret %Slot %v5
}

define internal %Slot @f_Chalk_Impl_SIG_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_SIG_FETCH(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_SIG_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([59 x i8], [59 x i8]* @si_Chalk_Impl_SIG_10, i64 0, i64 0), i64 58)
  %v3 = call %Slot @t2_box_str(%Str %v2)
  %v4 = call %Slot @f_Chalk_Impl_SIG_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  %v6 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v6
cont2:
  ret %Slot %v4
}

define internal %Slot @f_Chalk_Impl_SIG_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_SIG_FIRSTKEY(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_SIG_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([59 x i8], [59 x i8]* @si_Chalk_Impl_SIG_10, i64 0, i64 0), i64 58)
  %v3 = call %Slot @t2_box_str(%Str %v2)
  %v4 = call %Slot @f_Chalk_Impl_SIG_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  %v6 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v6
cont2:
  ret %Slot %v4
}

define internal %Slot @f_Chalk_Impl_SIG_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_SIG_NEXTKEY(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_SIG_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_5, i64 0, i64 0), i64 26)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Str @t2_slot_str(%Slot %a1)
  call void @t2_hset(%Slot %v4, %Str %v5, %Slot %a2)
  %v7 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v7, %Array* %v2)
  %v9 = call %Slot @t2_aref(%Array* %v7)
  %v10 = call %Slot @t2_slot(i8 0, i64 0)
  %v11 = select i1 %v0, %Slot %v9, %Slot %v10
  ret %Slot %v11
}

define internal %Slot @f_Chalk_Impl_SIG_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 3
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %r = call %Slot @f_Chalk_Impl_SIG_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  ret %Slot %r
}

define internal %Slot @f_Chalk_Impl_SIG_new(%Array* %a0) {
entry0:
  %v0.s = alloca %Scalar  ; my $self
  store %Scalar zeroinitializer, %Scalar* %v0.s
  %v0 = getelementptr %Scalar, %Scalar* %v0.s, i32 0, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Slot @t2_hnew()
  %v4 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_SIG_11, i64 0, i64 0), i64 16)
  %v5 = call %Slot @t2_bless(%Slot %v3, %Str %v4)
  %v6 = load %Slot, %Slot* %v0
  store %Slot %v5, %Slot* %v0
  %v8 = call %Slot @t2_hnew()
  %v9 = load %Slot, %Slot* %v0
  %v10 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_5, i64 0, i64 0), i64 26)
  call void @t2_hset(%Slot %v9, %Str %v10, %Slot %v8)
  %v12 = add i64 0, 1
  %v13 = call %Array* @t2_args_from(%Array* %a0, i64 %v12)
  %v14 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v14, %Array* %v13)
  %v16 = call i64 @t2_hcount(%Slot %v14)
  %v17 = call i1 @t2_truth_i64(i64 %v16)
  br i1 %v17, label %then1, label %else3
then1:
  %v18 = add i64 0, 0
  %v19 = call %Array* @t2_caller(i64 %v18)
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v19)
  %v22 = add i64 0, 1
  %v23 = call %Slot @t2_aget(%Array* %v20, i64 %v22)
  %v24 = add i64 0, 2
  %v25 = call %Slot @t2_aget(%Array* %v20, i64 %v24)
  %v26 = call %Str @t2_str(i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_SIG_12, i64 0, i64 0), i64 60)
  %v27 = call %Array* @t2_hkeys(%Slot %v14)
  %v28 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_13, i64 0, i64 0), i64 2)
  %v29 = call %Str @t2_join(%Str %v28, %Array* %v27)
  %v30 = call %Str @t2_concat(%Str %v26, %Str %v29)
  %v31 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_SIG_14, i64 0, i64 0), i64 4)
  %v32 = call %Str @t2_concat(%Str %v30, %Str %v31)
  %v33 = call %Str @t2_slot_str(%Slot %v23)
  %v34 = call %Str @t2_concat(%Str %v32, %Str %v33)
  %v35 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_SIG_15, i64 0, i64 0), i64 6)
  %v36 = call %Str @t2_concat(%Str %v34, %Str %v35)
  %v37 = call %Str @t2_slot_str(%Slot %v25)
  %v38 = call %Str @t2_concat(%Str %v36, %Str %v37)
  %v39 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_16, i64 0, i64 0), i64 2)
  %v40 = call %Str @t2_concat(%Str %v38, %Str %v39)
  %v41 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_SIG_17, i64 0, i64 0), i64 22)
  %v42 = call %Str @t2_die_msg(%Str %v40, %Str %v41)
  call void @t2_die_unwind(%Str %v42)
  %v44 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v44
dead2:
  unreachable
else3:
  br label %join4
join4:
  %v45 = load %Slot, %Slot* %v0
  ret %Slot %v45
}

define internal %Slot @f_Chalk_Impl_SIG_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @f_Chalk_Impl_SIG_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_SIG_refuse(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_SIG_2, i64 0, i64 0), i64 28)
  %v3 = call %Str @t2_slot_str(%Slot %a0)
  %v4 = call %Str @t2_concat(%Str %v2, %Str %v3)
  %v5 = call %Str @t2_str(i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_SIG_3, i64 0, i64 0), i64 1)
  %v6 = call %Str @t2_concat(%Str %v4, %Str %v5)
  call void @t2_eprint(%Str %v6)
  %v8 = add i64 0, 1
  %v9 = add i64 0, 255
  call void @t2_exit(i64 %v9)
  unreachable
dead1:
  unreachable
}

define internal %Slot @f_Chalk_Impl_SIG_refuse_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 0, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_1, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_SIG_refuse(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::Scalar
@si_Chalk_Impl_Scalar_1 = private unnamed_addr constant [28 x i8] c"Chalk::Impl::Scalar::$value\00"
@si_Chalk_Impl_Scalar_2 = private unnamed_addr constant [20 x i8] c"Chalk::Impl::Scalar\00"
@si_Chalk_Impl_Scalar_3 = private unnamed_addr constant [64 x i8] c"Unrecognized parameters for \22Chalk::Impl::Scalar\22 constructor: \00"
@si_Chalk_Impl_Scalar_4 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_Scalar_5 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_Scalar_6 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_Scalar_7 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_Scalar_8 = private unnamed_addr constant [23 x i8] c" at (eval 44) line 5.\0A\00"
define internal %Slot @f_Chalk_Impl_Scalar_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Scalar_1, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  ret %Slot %v3
}

define internal %Slot @f_Chalk_Impl_Scalar_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_Impl_Scalar_FETCH(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_Impl_Scalar_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Scalar_1, i64 0, i64 0), i64 27)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Scalar_1, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %a0, %Str %v5, %Slot %a1)
  %v7 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v7, %Array* %v2)
  %v9 = call %Slot @t2_aref(%Array* %v7)
  %v10 = call %Slot @t2_slot(i8 0, i64 0)
  %v11 = select i1 %v0, %Slot %v9, %Slot %v10
  ret %Slot %v11
}

define internal %Slot @f_Chalk_Impl_Scalar_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_Impl_Scalar_STORE(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @f_Chalk_Impl_Scalar_new(%Array* %a0) {
entry0:
  %v0.s = alloca %Scalar  ; my $self
  store %Scalar zeroinitializer, %Scalar* %v0.s
  %v0 = getelementptr %Scalar, %Scalar* %v0.s, i32 0, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Slot @t2_hnew()
  %v4 = call %Str @t2_str(i8* getelementptr ([20 x i8], [20 x i8]* @si_Chalk_Impl_Scalar_2, i64 0, i64 0), i64 19)
  %v5 = call %Slot @t2_bless(%Slot %v3, %Str %v4)
  %v6 = load %Slot, %Slot* %v0
  store %Slot %v5, %Slot* %v0
  %v8 = load %Slot, %Slot* %v0
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  %v10 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Scalar_1, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v8, %Str %v10, %Slot %v9)
  %v12 = add i64 0, 1
  %v13 = call %Array* @t2_args_from(%Array* %a0, i64 %v12)
  %v14 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v14, %Array* %v13)
  %v16 = call i64 @t2_hcount(%Slot %v14)
  %v17 = call i1 @t2_truth_i64(i64 %v16)
  br i1 %v17, label %then1, label %else3
then1:
  %v18 = add i64 0, 0
  %v19 = call %Array* @t2_caller(i64 %v18)
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v19)
  %v22 = add i64 0, 1
  %v23 = call %Slot @t2_aget(%Array* %v20, i64 %v22)
  %v24 = add i64 0, 2
  %v25 = call %Slot @t2_aget(%Array* %v20, i64 %v24)
  %v26 = call %Str @t2_str(i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_Scalar_3, i64 0, i64 0), i64 63)
  %v27 = call %Array* @t2_hkeys(%Slot %v14)
  %v28 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_4, i64 0, i64 0), i64 2)
  %v29 = call %Str @t2_join(%Str %v28, %Array* %v27)
  %v30 = call %Str @t2_concat(%Str %v26, %Str %v29)
  %v31 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Scalar_5, i64 0, i64 0), i64 4)
  %v32 = call %Str @t2_concat(%Str %v30, %Str %v31)
  %v33 = call %Str @t2_slot_str(%Slot %v23)
  %v34 = call %Str @t2_concat(%Str %v32, %Str %v33)
  %v35 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Scalar_6, i64 0, i64 0), i64 6)
  %v36 = call %Str @t2_concat(%Str %v34, %Str %v35)
  %v37 = call %Str @t2_slot_str(%Slot %v25)
  %v38 = call %Str @t2_concat(%Str %v36, %Str %v37)
  %v39 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_7, i64 0, i64 0), i64 2)
  %v40 = call %Str @t2_concat(%Str %v38, %Str %v39)
  %v41 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_Scalar_8, i64 0, i64 0), i64 22)
  %v42 = call %Str @t2_die_msg(%Str %v40, %Str %v41)
  call void @t2_die_unwind(%Str %v42)
  %v44 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v44
dead2:
  unreachable
else3:
  br label %join4
join4:
  %v45 = load %Slot, %Slot* %v0
  ret %Slot %v45
}

define internal %Slot @f_Chalk_Impl_Scalar_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @f_Chalk_Impl_Scalar_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::MOP::Class
@si_Chalk_MOP_Class_1 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::$name\00"
@si_Chalk_MOP_Class_2 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::_refuse\00"
@si_Chalk_MOP_Class_3 = private unnamed_addr constant [29 x i8] c"chalk: refused at run time: \00"
@si_Chalk_MOP_Class_4 = private unnamed_addr constant [2 x i8] c"\0A\00"
@si_Chalk_MOP_Class_5 = private unnamed_addr constant [11 x i8] c"the stash \00"
@si_Chalk_MOP_Class_6 = private unnamed_addr constant [63 x i8] c":: emptied or assigned whole (a change to the MOP at run time)\00"
@si_Chalk_MOP_Class_7 = private unnamed_addr constant [25 x i8] c"a delete from the stash \00"
@si_Chalk_MOP_Class_8 = private unnamed_addr constant [37 x i8] c":: (a change to the MOP at run time)\00"
@si_Chalk_MOP_Class_9 = private unnamed_addr constant [36 x i8] c"Chalk::MOP::Class::$symbols_unknown\00"
@si_Chalk_MOP_Class_10 = private unnamed_addr constant [28 x i8] c"Chalk::MOP::Class::$symbols\00"
@si_Chalk_MOP_Class_11 = private unnamed_addr constant [9 x i8] c"whether \00"
@si_Chalk_MOP_Class_12 = private unnamed_addr constant [10 x i8] c":: holds \00"
@si_Chalk_MOP_Class_13 = private unnamed_addr constant [82 x i8] c" (its presence is not known: the toolchain made it, or no symbol table was given)\00"
@si_Chalk_MOP_Class_14 = private unnamed_addr constant [23 x i8] c"the keys of the stash \00"
@si_Chalk_MOP_Class_15 = private unnamed_addr constant [46 x i8] c":: (perl's own names in it are not all known)\00"
@si_Chalk_MOP_Class_16 = private unnamed_addr constant [24 x i8] c"a store into the stash \00"
@si_Chalk_MOP_Class_17 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::$sealed\00"
@si_Chalk_MOP_Class_18 = private unnamed_addr constant [20 x i8] c"Chalk::MOP::Class: \00"
@si_Chalk_MOP_Class_19 = private unnamed_addr constant [19 x i8] c" on sealed class '\00"
@si_Chalk_MOP_Class_20 = private unnamed_addr constant [6 x i8] c"' -- \00"
@si_Chalk_MOP_Class_21 = private unnamed_addr constant [29 x i8] c"construction ended at seal()\00"
@si_Chalk_MOP_Class_22 = private unnamed_addr constant [37 x i8] c" at lib/Chalk/MOP/Class.pm line 42.\0A\00"
@si_Chalk_MOP_Class_23 = private unnamed_addr constant [16 x i8] c"declare_symbols\00"
@si_Chalk_MOP_Class_24 = private unnamed_addr constant [18 x i8] c"Chalk::MOP::Class\00"
@si_Chalk_MOP_Class_25 = private unnamed_addr constant [5 x i8] c"name\00"
@si_Chalk_MOP_Class_26 = private unnamed_addr constant [77 x i8] c"Required parameter 'name' is missing for \22Chalk::MOP::Class\22 constructor at \00"
@si_Chalk_MOP_Class_27 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_MOP_Class_28 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_MOP_Class_29 = private unnamed_addr constant [23 x i8] c" at (eval 44) line 4.\0A\00"
@si_Chalk_MOP_Class_30 = private unnamed_addr constant [11 x i8] c"superclass\00"
@si_Chalk_MOP_Class_31 = private unnamed_addr constant [31 x i8] c"Chalk::MOP::Class::$superclass\00"
@si_Chalk_MOP_Class_32 = private unnamed_addr constant [12 x i8] c"parent_name\00"
@si_Chalk_MOP_Class_33 = private unnamed_addr constant [32 x i8] c"Chalk::MOP::Class::$parent_name\00"
@si_Chalk_MOP_Class_34 = private unnamed_addr constant [4 x i8] c"mop\00"
@si_Chalk_MOP_Class_35 = private unnamed_addr constant [76 x i8] c"Required parameter 'mop' is missing for \22Chalk::MOP::Class\22 constructor at \00"
@si_Chalk_MOP_Class_36 = private unnamed_addr constant [23 x i8] c" at (eval 44) line 8.\0A\00"
@si_Chalk_MOP_Class_37 = private unnamed_addr constant [24 x i8] c"Chalk::MOP::Class::$mop\00"
@si_Chalk_MOP_Class_38 = private unnamed_addr constant [9 x i8] c"is_class\00"
@si_Chalk_MOP_Class_39 = private unnamed_addr constant [29 x i8] c"Chalk::MOP::Class::$is_class\00"
@si_Chalk_MOP_Class_40 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::@fields\00"
@si_Chalk_MOP_Class_41 = private unnamed_addr constant [28 x i8] c"Chalk::MOP::Class::@methods\00"
@si_Chalk_MOP_Class_42 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::@subs\00"
@si_Chalk_MOP_Class_43 = private unnamed_addr constant [28 x i8] c"Chalk::MOP::Class::@imports\00"
@si_Chalk_MOP_Class_44 = private unnamed_addr constant [34 x i8] c"Chalk::MOP::Class::@adjust_blocks\00"
@si_Chalk_MOP_Class_45 = private unnamed_addr constant [37 x i8] c"Chalk::MOP::Class::@class_scope_vars\00"
@si_Chalk_MOP_Class_46 = private unnamed_addr constant [31 x i8] c"Chalk::MOP::Class::@statements\00"
@si_Chalk_MOP_Class_47 = private unnamed_addr constant [34 x i8] c"Chalk::MOP::Class::@use_constants\00"
@si_Chalk_MOP_Class_48 = private unnamed_addr constant [29 x i8] c"Chalk::MOP::Class::@unloaded\00"
@si_Chalk_MOP_Class_49 = private unnamed_addr constant [30 x i8] c"Chalk::MOP::Class::%overloads\00"
@si_Chalk_MOP_Class_50 = private unnamed_addr constant [38 x i8] c"Chalk::MOP::Class::$overload_fallback\00"
@si_Chalk_MOP_Class_51 = private unnamed_addr constant [32 x i8] c"Chalk::MOP::Class::$constructor\00"
@si_Chalk_MOP_Class_52 = private unnamed_addr constant [62 x i8] c"Unrecognized parameters for \22Chalk::MOP::Class\22 constructor: \00"
@si_Chalk_MOP_Class_53 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_MOP_Class_54 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_MOP_Class_55 = private unnamed_addr constant [24 x i8] c" at (eval 44) line 26.\0A\00"
define internal %Slot @f_Chalk_MOP_Class_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_str(i8* getelementptr ([11 x i8], [11 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 10)
  %v5 = call %Str @t2_slot_str(%Slot %v3)
  %v6 = call %Str @t2_concat(%Str %v4, %Str %v5)
  %v7 = call %Str @t2_str(i8* getelementptr ([63 x i8], [63 x i8]* @si_Chalk_MOP_Class_6, i64 0, i64 0), i64 62)
  %v8 = call %Str @t2_concat(%Str %v6, %Str %v7)
  %v9 = call %Slot @t2_box_str(%Str %v8)
  %v10 = call %Slot @f_Chalk_MOP_Class__refuse(%Slot %v9)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  %v12 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v12
cont2:
  ret %Slot %v10
}

define internal %Slot @f_Chalk_MOP_Class_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_MOP_Class_CLEAR(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_7, i64 0, i64 0), i64 24)
  %v5 = call %Str @t2_slot_str(%Slot %v3)
  %v6 = call %Str @t2_concat(%Str %v4, %Str %v5)
  %v7 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_8, i64 0, i64 0), i64 36)
  %v8 = call %Str @t2_concat(%Str %v6, %Str %v7)
  %v9 = call %Slot @t2_box_str(%Str %v8)
  %v10 = call %Slot @f_Chalk_MOP_Class__refuse(%Slot %v9)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  %v12 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v12
cont2:
  ret %Slot %v10
}

define internal %Slot @f_Chalk_MOP_Class_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_MOP_Class_DELETE(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %Scalar  ; my $key
  store %Scalar zeroinitializer, %Scalar* %v0.s
  %v0 = getelementptr %Scalar, %Scalar* %v0.s, i32 0, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = load %Slot, %Slot* %v0
  store %Slot %a1, %Slot* %v0
  %v5 = load %Slot, %Slot* %v0
  %v6 = call %Slot @f_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %v5)
  %v7 = load i1, i1* @t2_dying
  br i1 %v7, label %unwind1, label %cont2
unwind1:
  %v8 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v8
cont2:
  %v9 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 24)
  %v10 = call %Slot @t2_hget(%Slot %a0, %Str %v9)
  %v11 = load %Slot, %Slot* %v0
  %v12 = call i1 @t2_defined(%Slot %v6)
  br i1 %v12, label %then3, label %else4
then3:
  %v13 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v13, %Slot %v6)
  %v15 = call %Slot @t2_aref(%Array* %v13)
  %v16 = select i1 %v1, %Slot %v15, %Slot %v6
  br label %join7
else4:
  %v17 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_11, i64 0, i64 0), i64 8)
  %v18 = call %Str @t2_slot_str(%Slot %v10)
  %v19 = call %Str @t2_concat(%Str %v17, %Str %v18)
  %v20 = call %Str @t2_str(i8* getelementptr ([10 x i8], [10 x i8]* @si_Chalk_MOP_Class_12, i64 0, i64 0), i64 9)
  %v21 = call %Str @t2_concat(%Str %v19, %Str %v20)
  %v22 = call %Str @t2_slot_str(%Slot %v11)
  %v23 = call %Str @t2_concat(%Str %v21, %Str %v22)
  %v24 = call %Str @t2_str(i8* getelementptr ([82 x i8], [82 x i8]* @si_Chalk_MOP_Class_13, i64 0, i64 0), i64 81)
  %v25 = call %Str @t2_concat(%Str %v23, %Str %v24)
  %v26 = call %Slot @t2_box_str(%Str %v25)
  %v27 = call %Slot @f_Chalk_MOP_Class__refuse(%Slot %v26)
  %v28 = load i1, i1* @t2_dying
  br i1 %v28, label %unwind5, label %cont6
unwind5:
  %v29 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v29
cont6:
  %v30 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v30, %Slot %v27)
  %v32 = call %Slot @t2_aref(%Array* %v30)
  %v33 = select i1 %v1, %Slot %v32, %Slot %v27
  br label %join7
join7:
  %v34 = phi %Slot [ %v16, %then3 ], [ %v33, %cont6 ]
  ret %Slot %v34
}

define internal %Slot @f_Chalk_MOP_Class_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_MOP_Class_EXISTS(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @f_Chalk_MOP_Class_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %Scalar  ; my $key
  store %Scalar zeroinitializer, %Scalar* %v0.s
  %v0 = getelementptr %Scalar, %Scalar* %v0.s, i32 0, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = load %Slot, %Slot* %v0
  store %Slot %a1, %Slot* %v0
  %v5 = load %Slot, %Slot* %v0
  %v6 = call %Slot @f_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %v5)
  %v7 = load i1, i1* @t2_dying
  br i1 %v7, label %unwind1, label %cont2
unwind1:
  %v8 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v8
cont2:
  %v9 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 24)
  %v10 = call %Slot @t2_hget(%Slot %a0, %Str %v9)
  %v11 = load %Slot, %Slot* %v0
  %v12 = call i1 @t2_defined(%Slot %v6)
  br i1 %v12, label %then3, label %else4
then3:
  %v13 = call i1 @t2_truth_slot(%Slot %v6)
  br i1 %v13, label %then7, label %else8
else4:
  %v14 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_11, i64 0, i64 0), i64 8)
  %v15 = call %Str @t2_slot_str(%Slot %v10)
  %v16 = call %Str @t2_concat(%Str %v14, %Str %v15)
  %v17 = call %Str @t2_str(i8* getelementptr ([10 x i8], [10 x i8]* @si_Chalk_MOP_Class_12, i64 0, i64 0), i64 9)
  %v18 = call %Str @t2_concat(%Str %v16, %Str %v17)
  %v19 = call %Str @t2_slot_str(%Slot %v11)
  %v20 = call %Str @t2_concat(%Str %v18, %Str %v19)
  %v21 = call %Str @t2_str(i8* getelementptr ([82 x i8], [82 x i8]* @si_Chalk_MOP_Class_13, i64 0, i64 0), i64 81)
  %v22 = call %Str @t2_concat(%Str %v20, %Str %v21)
  %v23 = call %Slot @t2_box_str(%Str %v22)
  %v24 = call %Slot @f_Chalk_MOP_Class__refuse(%Slot %v23)
  %v25 = load i1, i1* @t2_dying
  br i1 %v25, label %unwind5, label %cont6
unwind5:
  %v26 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v26
cont6:
  %v27 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v27, %Slot %v24)
  %v29 = call %Slot @t2_aref(%Array* %v27)
  %v30 = select i1 %v1, %Slot %v29, %Slot %v24
  br label %join10
then7:
  %v31 = add i64 0, 1
  %v32 = call %Slot @t2_box_i64(i64 %v31)
  br label %join9
else8:
  %v33 = call %Slot @t2_slot(i8 0, i64 0)
  br label %join9
join9:
  %v34 = phi %Slot [ %v32, %then7 ], [ %v33, %else8 ]
  %v35 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v35, %Slot %v34)
  %v37 = call %Slot @t2_aref(%Array* %v35)
  %v38 = select i1 %v1, %Slot %v37, %Slot %v34
  br label %join10
join10:
  %v39 = phi %Slot [ %v38, %join9 ], [ %v30, %cont6 ]
  ret %Slot %v39
}

define internal %Slot @f_Chalk_MOP_Class_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_MOP_Class_FETCH(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @f_Chalk_MOP_Class_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_MOP_Class_14, i64 0, i64 0), i64 22)
  %v5 = call %Str @t2_slot_str(%Slot %v3)
  %v6 = call %Str @t2_concat(%Str %v4, %Str %v5)
  %v7 = call %Str @t2_str(i8* getelementptr ([46 x i8], [46 x i8]* @si_Chalk_MOP_Class_15, i64 0, i64 0), i64 45)
  %v8 = call %Str @t2_concat(%Str %v6, %Str %v7)
  %v9 = call %Slot @t2_box_str(%Str %v8)
  %v10 = call %Slot @f_Chalk_MOP_Class__refuse(%Slot %v9)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  %v12 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v12
cont2:
  ret %Slot %v10
}

define internal %Slot @f_Chalk_MOP_Class_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_MOP_Class_FIRSTKEY(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_MOP_Class_14, i64 0, i64 0), i64 22)
  %v5 = call %Str @t2_slot_str(%Slot %v3)
  %v6 = call %Str @t2_concat(%Str %v4, %Str %v5)
  %v7 = call %Str @t2_str(i8* getelementptr ([46 x i8], [46 x i8]* @si_Chalk_MOP_Class_15, i64 0, i64 0), i64 45)
  %v8 = call %Str @t2_concat(%Str %v6, %Str %v7)
  %v9 = call %Slot @t2_box_str(%Str %v8)
  %v10 = call %Slot @f_Chalk_MOP_Class__refuse(%Slot %v9)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  %v12 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v12
cont2:
  ret %Slot %v10
}

define internal %Slot @f_Chalk_MOP_Class_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_MOP_Class_NEXTKEY(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_MOP_Class_16, i64 0, i64 0), i64 23)
  %v5 = call %Str @t2_slot_str(%Slot %v3)
  %v6 = call %Str @t2_concat(%Str %v4, %Str %v5)
  %v7 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_8, i64 0, i64 0), i64 36)
  %v8 = call %Str @t2_concat(%Str %v6, %Str %v7)
  %v9 = call %Slot @t2_box_str(%Str %v8)
  %v10 = call %Slot @f_Chalk_MOP_Class__refuse(%Slot %v9)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  %v12 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v12
cont2:
  ret %Slot %v10
}

define internal %Slot @f_Chalk_MOP_Class_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 3
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %r = call %Slot @f_Chalk_MOP_Class_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_1(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v2
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_1_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_MOP_Class___DEFAULT_1(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_13(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_13_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_MOP_Class___DEFAULT_13(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_16(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_16_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_MOP_Class___DEFAULT_16(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_17(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v2
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_17_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_MOP_Class___DEFAULT_17(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_19(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_hnew()
  ret %Slot %v2
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_19_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_MOP_Class___DEFAULT_19(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_2(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v2
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_2_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_MOP_Class___DEFAULT_2(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_4(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @f_Chalk_MOP_Class___DEFAULT_4_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_MOP_Class___DEFAULT_4(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class__assert_unsealed(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_17, i64 0, i64 0), i64 26)
  %v6 = call %Slot @t2_hget(%Slot %a0, %Str %v5)
  %v7 = call i1 @t2_truth_slot(%Slot %v6)
  br i1 %v7, label %then1, label %else3
then1:
  %v8 = call %Str @t2_str(i8* getelementptr ([20 x i8], [20 x i8]* @si_Chalk_MOP_Class_18, i64 0, i64 0), i64 19)
  %v9 = call %Str @t2_slot_str(%Slot %a1)
  %v10 = call %Str @t2_concat(%Str %v8, %Str %v9)
  %v11 = call %Str @t2_str(i8* getelementptr ([19 x i8], [19 x i8]* @si_Chalk_MOP_Class_19, i64 0, i64 0), i64 18)
  %v12 = call %Str @t2_concat(%Str %v10, %Str %v11)
  %v13 = call %Str @t2_slot_str(%Slot %v4)
  %v14 = call %Str @t2_concat(%Str %v12, %Str %v13)
  %v15 = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_MOP_Class_20, i64 0, i64 0), i64 5)
  %v16 = call %Str @t2_concat(%Str %v14, %Str %v15)
  %v17 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_21, i64 0, i64 0), i64 28)
  %v18 = call %Str @t2_concat(%Str %v16, %Str %v17)
  %v19 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_22, i64 0, i64 0), i64 36)
  %v20 = call %Str @t2_die_msg(%Str %v18, %Str %v19)
  call void @t2_die_unwind(%Str %v20)
  %v22 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v22
dead2:
  unreachable
else3:
  br label %join4
join4:
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v2)
  %v25 = call %Slot @t2_aref(%Array* %v23)
  %v26 = call %Slot @t2_slot(i8 0, i64 0)
  %v27 = select i1 %v0, %Slot %v25, %Slot %v26
  ret %Slot %v27
}

define internal %Slot @f_Chalk_MOP_Class__assert_unsealed_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_MOP_Class__assert_unsealed(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @f_Chalk_MOP_Class__refuse(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_3, i64 0, i64 0), i64 28)
  %v3 = call %Str @t2_slot_str(%Slot %a0)
  %v4 = call %Str @t2_concat(%Str %v2, %Str %v3)
  %v5 = call %Str @t2_str(i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_MOP_Class_4, i64 0, i64 0), i64 1)
  %v6 = call %Str @t2_concat(%Str %v4, %Str %v5)
  call void @t2_eprint(%Str %v6)
  %v8 = add i64 0, 1
  %v9 = add i64 0, 255
  call void @t2_exit(i64 %v9)
  unreachable
dead1:
  unreachable
}

define internal %Slot @f_Chalk_MOP_Class__refuse_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 0, i64 1, i64 1, i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_2, i64 0, i64 0), i64 26)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @f_Chalk_MOP_Class__refuse(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class_declare_symbols(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = call %Slot @t2_hnew()
  %v1 = call %Slot @t2_hnew()
  %v2 = load i1, i1* @t2_want
  %v3 = load i1, i1* @t2_void
  %v4 = call %Array* @t2_new_array()
  %v5 = call %Str @t2_str(i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_MOP_Class_23, i64 0, i64 0), i64 15)
  %v6 = call %Slot @t2_box_str(%Str %v5)
  %v7 = add i1 0, 0
  %v8 = add i1 0, 1
  store i1 %v7, i1* @t2_want
  store i1 %v8, i1* @t2_void
  %v10 = call %Slot @f_Chalk_MOP_Class__assert_unsealed(%Slot %a0, %Slot %v6)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  %v12 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v12
cont2:
  %v13 = call %Array* @t2_hpairs(%Slot %a1)
  %v14 = call %Slot @t2_hderef_r(%Slot %a1)
  %v15 = call %Array* @t2_hkeys(%Slot %v14)
  %v16 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v16, %Array* %v15)
  %v18 = add i64 0, 0
  br label %loop3
loop3:
  %v19 = phi i64 [ %v18, %cont2 ], [ %v28, %body4 ]
  %v20 = call %Slot @t2_aget(%Array* %v16, i64 %v19)
  %v21 = call i64 @t2_alen(%Array* %v16)
  %v22 = icmp sgt i64 %v21, %v19
  br i1 %v22, label %body4, label %exit5
body4:
  %v23 = call %Str @t2_slot_str(%Slot %v20)
  %v24 = call %Slot @t2_hget(%Slot %a1, %Str %v23)
  %v25 = call %Str @t2_slot_str(%Slot %v20)
  call void @t2_hset(%Slot %v1, %Str %v25, %Slot %v24)
  %v27 = add i64 0, 1
  %v28 = add i64 %v19, %v27
  br label %loop3
exit5:
  %v29 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_10, i64 0, i64 0), i64 27)
  %v30 = call %Slot @t2_hget(%Slot %a0, %Str %v29)
  %v31 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_10, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %a0, %Str %v31, %Slot %v1)
  br label %loop6
loop6:
  %v33 = phi i64 [ %v18, %exit5 ], [ %v42, %body7 ]
  %v34 = call %Array* @t2_aderef(%Slot %a2)
  %v35 = call i64 @t2_alen(%Array* %v34)
  %v36 = icmp sgt i64 %v35, %v33
  br i1 %v36, label %body7, label %exit8
body7:
  %v37 = call %Slot @t2_aget(%Array* %v34, i64 %v33)
  %v38 = add i64 0, 1
  %v39 = call %Slot @t2_box_i64(i64 %v38)
  %v40 = call %Str @t2_slot_str(%Slot %v37)
  call void @t2_hset(%Slot %v0, %Str %v40, %Slot %v39)
  %v42 = add i64 %v33, %v38
  br label %loop6
exit8:
  %v43 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_9, i64 0, i64 0), i64 35)
  %v44 = call %Slot @t2_hget(%Slot %a0, %Str %v43)
  %v45 = call %Slot @t2_aget(%Array* %v34, i64 %v33)
  %v46 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_9, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %a0, %Str %v46, %Slot %v0)
  %v48 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v48, %Array* %v4)
  %v50 = call %Slot @t2_aref(%Array* %v48)
  %v51 = call %Slot @t2_slot(i8 0, i64 0)
  %v52 = select i1 %v2, %Slot %v50, %Slot %v51
  ret %Slot %v52
}

define internal %Slot @f_Chalk_MOP_Class_declare_symbols_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 3
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %r = call %Slot @f_Chalk_MOP_Class_declare_symbols(%Slot %a0, %Slot %a1, %Slot %a2)
  ret %Slot %r
}

define internal %Slot @f_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_9, i64 0, i64 0), i64 35)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_10, i64 0, i64 0), i64 27)
  %v5 = call %Slot @t2_hget(%Slot %a0, %Str %v4)
  %v6 = call i1 @t2_defined(%Slot %v5)
  br i1 %v6, label %then1, label %else2
then1:
  %v7 = call %Str @t2_slot_str(%Slot %a1)
  %v8 = call %Slot @t2_hget(%Slot %v3, %Str %v7)
  %v9 = call i1 @t2_truth_slot(%Slot %v8)
  %v10 = add i1 0, 0
  %v11 = icmp eq i1 %v9, %v10
  br label %join3
else2:
  br label %join3
join3:
  %v12 = phi i1 [ %v6, %else2 ], [ %v11, %then1 ]
  %v13 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_10, i64 0, i64 0), i64 27)
  %v14 = call %Slot @t2_hget(%Slot %a0, %Str %v13)
  %v15 = add i1 0, 0
  %v16 = icmp eq i1 %v12, %v15
  br i1 %v16, label %then4, label %else5
then4:
  %v17 = call %Slot @t2_slot(i8 0, i64 0)
  br label %join9
else5:
  %v18 = call %Str @t2_slot_str(%Slot %a1)
  %v19 = call i1 @t2_hexists(%Slot %v14, %Str %v18)
  br i1 %v19, label %then6, label %else7
then6:
  %v20 = add i64 0, 1
  br label %join8
else7:
  %v21 = add i64 0, 0
  br label %join8
join8:
  %v22 = phi i64 [ %v20, %then6 ], [ %v21, %else7 ]
  %v23 = call %Slot @t2_box_i64(i64 %v22)
  br label %join9
join9:
  %v24 = phi %Slot [ %v17, %then4 ], [ %v23, %join8 ]
  ret %Slot %v24
}

define internal %Slot @f_Chalk_MOP_Class_has_symbol_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %n = call i64 @t2_alen(%Array* %args)
  %ok = icmp eq i64 %n, 2
  br i1 %ok, label %call, label %bad
bad:
  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)
  unreachable
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @f_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @f_Chalk_MOP_Class_new(%Array* %a0) {
entry0:
  %v0.s = alloca %Scalar  ; my $self
  store %Scalar zeroinitializer, %Scalar* %v0.s
  %v0 = getelementptr %Scalar, %Scalar* %v0.s, i32 0, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = add i64 0, 0
  %v4 = call %Slot @t2_aget(%Array* %a0, i64 %v3)
  %v5 = add i64 0, 1
  %v6 = call %Array* @t2_args_from(%Array* %a0, i64 %v5)
  %v7 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v7, %Array* %v6)
  %v9 = call %Slot @t2_hnew()
  %v10 = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_24, i64 0, i64 0), i64 17)
  %v11 = call %Slot @t2_bless(%Slot %v9, %Str %v10)
  %v12 = load %Slot, %Slot* %v0
  store %Slot %v11, %Slot* %v0
  %v14 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_MOP_Class_25, i64 0, i64 0), i64 4)
  %v15 = call i1 @t2_hexists(%Slot %v7, %Str %v14)
  br i1 %v15, label %then1, label %else2
then1:
  br label %join4
else2:
  %v16 = add i64 0, 0
  %v17 = call %Array* @t2_caller(i64 %v16)
  %v18 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v18, %Array* %v17)
  %v20 = add i64 0, 1
  %v21 = call %Slot @t2_aget(%Array* %v18, i64 %v20)
  %v22 = add i64 0, 2
  %v23 = call %Slot @t2_aget(%Array* %v18, i64 %v22)
  %v24 = call %Str @t2_str(i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_MOP_Class_26, i64 0, i64 0), i64 76)
  %v25 = call %Str @t2_slot_str(%Slot %v21)
  %v26 = call %Str @t2_concat(%Str %v24, %Str %v25)
  %v27 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_27, i64 0, i64 0), i64 6)
  %v28 = call %Str @t2_concat(%Str %v26, %Str %v27)
  %v29 = call %Str @t2_slot_str(%Slot %v23)
  %v30 = call %Str @t2_concat(%Str %v28, %Str %v29)
  %v31 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_28, i64 0, i64 0), i64 2)
  %v32 = call %Str @t2_concat(%Str %v30, %Str %v31)
  %v33 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_MOP_Class_29, i64 0, i64 0), i64 22)
  %v34 = call %Str @t2_die_msg(%Str %v32, %Str %v33)
  call void @t2_die_unwind(%Str %v34)
  %v36 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v36
dead3:
  unreachable
join4:
  %v37 = call %Slot @t2_hdelete(%Slot %v7, %Str %v14)
  %v38 = load %Slot, %Slot* %v0
  %v39 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 24)
  call void @t2_hset(%Slot %v38, %Str %v39, %Slot %v37)
  %v41 = load %Slot, %Slot* %v0
  %v42 = call %Str @t2_str(i8* getelementptr ([11 x i8], [11 x i8]* @si_Chalk_MOP_Class_30, i64 0, i64 0), i64 10)
  %v43 = call i1 @t2_hexists(%Slot %v7, %Str %v42)
  br i1 %v43, label %then5, label %else6
then5:
  %v44 = call %Slot @t2_hdelete(%Slot %v7, %Str %v42)
  br label %join9
else6:
  %v45 = call %Slot @f_Chalk_MOP_Class___DEFAULT_1(%Slot %v41)
  %v46 = load i1, i1* @t2_dying
  br i1 %v46, label %unwind7, label %cont8
unwind7:
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v47
cont8:
  br label %join9
join9:
  %v48 = phi %Slot [ %v44, %then5 ], [ %v45, %cont8 ]
  %v49 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_MOP_Class_31, i64 0, i64 0), i64 30)
  call void @t2_hset(%Slot %v38, %Str %v49, %Slot %v48)
  %v51 = load %Slot, %Slot* %v0
  %v52 = call %Str @t2_str(i8* getelementptr ([12 x i8], [12 x i8]* @si_Chalk_MOP_Class_32, i64 0, i64 0), i64 11)
  %v53 = call i1 @t2_hexists(%Slot %v7, %Str %v52)
  br i1 %v53, label %then10, label %else11
then10:
  %v54 = call %Slot @t2_hdelete(%Slot %v7, %Str %v52)
  br label %join14
else11:
  %v55 = call %Slot @f_Chalk_MOP_Class___DEFAULT_2(%Slot %v51)
  %v56 = load i1, i1* @t2_dying
  br i1 %v56, label %unwind12, label %cont13
unwind12:
  %v57 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v57
cont13:
  br label %join14
join14:
  %v58 = phi %Slot [ %v54, %then10 ], [ %v55, %cont13 ]
  %v59 = call %Str @t2_str(i8* getelementptr ([32 x i8], [32 x i8]* @si_Chalk_MOP_Class_33, i64 0, i64 0), i64 31)
  call void @t2_hset(%Slot %v38, %Str %v59, %Slot %v58)
  %v61 = call %Str @t2_str(i8* getelementptr ([4 x i8], [4 x i8]* @si_Chalk_MOP_Class_34, i64 0, i64 0), i64 3)
  %v62 = call i1 @t2_hexists(%Slot %v7, %Str %v61)
  br i1 %v62, label %then15, label %else16
then15:
  br label %join18
else16:
  %v63 = add i64 0, 0
  %v64 = call %Array* @t2_caller(i64 %v63)
  %v65 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v65, %Array* %v64)
  %v67 = add i64 0, 1
  %v68 = call %Slot @t2_aget(%Array* %v65, i64 %v67)
  %v69 = add i64 0, 2
  %v70 = call %Slot @t2_aget(%Array* %v65, i64 %v69)
  %v71 = call %Str @t2_str(i8* getelementptr ([76 x i8], [76 x i8]* @si_Chalk_MOP_Class_35, i64 0, i64 0), i64 75)
  %v72 = call %Str @t2_slot_str(%Slot %v68)
  %v73 = call %Str @t2_concat(%Str %v71, %Str %v72)
  %v74 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_27, i64 0, i64 0), i64 6)
  %v75 = call %Str @t2_concat(%Str %v73, %Str %v74)
  %v76 = call %Str @t2_slot_str(%Slot %v70)
  %v77 = call %Str @t2_concat(%Str %v75, %Str %v76)
  %v78 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_28, i64 0, i64 0), i64 2)
  %v79 = call %Str @t2_concat(%Str %v77, %Str %v78)
  %v80 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_MOP_Class_36, i64 0, i64 0), i64 22)
  %v81 = call %Str @t2_die_msg(%Str %v79, %Str %v80)
  call void @t2_die_unwind(%Str %v81)
  %v83 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v83
dead17:
  unreachable
join18:
  %v84 = call %Slot @t2_hdelete(%Slot %v7, %Str %v61)
  %v85 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_MOP_Class_37, i64 0, i64 0), i64 23)
  call void @t2_hset(%Slot %v38, %Str %v85, %Slot %v84)
  %v87 = load %Slot, %Slot* %v0
  %v88 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_38, i64 0, i64 0), i64 8)
  %v89 = call i1 @t2_hexists(%Slot %v7, %Str %v88)
  br i1 %v89, label %then19, label %else20
then19:
  %v90 = call %Slot @t2_hdelete(%Slot %v7, %Str %v88)
  br label %join23
else20:
  %v91 = call %Slot @f_Chalk_MOP_Class___DEFAULT_4(%Slot %v87)
  %v92 = load i1, i1* @t2_dying
  br i1 %v92, label %unwind21, label %cont22
unwind21:
  %v93 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v93
cont22:
  br label %join23
join23:
  %v94 = phi %Slot [ %v90, %then19 ], [ %v91, %cont22 ]
  %v95 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_39, i64 0, i64 0), i64 28)
  call void @t2_hset(%Slot %v38, %Str %v95, %Slot %v94)
  %v97 = call %Array* @t2_new_array()
  %v98 = call %Slot @t2_aref(%Array* %v97)
  %v99 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_40, i64 0, i64 0), i64 26)
  call void @t2_hset(%Slot %v38, %Str %v99, %Slot %v98)
  %v101 = call %Array* @t2_new_array()
  %v102 = call %Slot @t2_aref(%Array* %v101)
  %v103 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_41, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v38, %Str %v103, %Slot %v102)
  %v105 = call %Array* @t2_new_array()
  %v106 = call %Slot @t2_aref(%Array* %v105)
  %v107 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_42, i64 0, i64 0), i64 24)
  call void @t2_hset(%Slot %v38, %Str %v107, %Slot %v106)
  %v109 = call %Array* @t2_new_array()
  %v110 = call %Slot @t2_aref(%Array* %v109)
  %v111 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_43, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v38, %Str %v111, %Slot %v110)
  %v113 = call %Array* @t2_new_array()
  %v114 = call %Slot @t2_aref(%Array* %v113)
  %v115 = call %Str @t2_str(i8* getelementptr ([34 x i8], [34 x i8]* @si_Chalk_MOP_Class_44, i64 0, i64 0), i64 33)
  call void @t2_hset(%Slot %v38, %Str %v115, %Slot %v114)
  %v117 = call %Array* @t2_new_array()
  %v118 = call %Slot @t2_aref(%Array* %v117)
  %v119 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_45, i64 0, i64 0), i64 36)
  call void @t2_hset(%Slot %v38, %Str %v119, %Slot %v118)
  %v121 = call %Array* @t2_new_array()
  %v122 = call %Slot @t2_aref(%Array* %v121)
  %v123 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_MOP_Class_46, i64 0, i64 0), i64 30)
  call void @t2_hset(%Slot %v38, %Str %v123, %Slot %v122)
  %v125 = call %Array* @t2_new_array()
  %v126 = call %Slot @t2_aref(%Array* %v125)
  %v127 = call %Str @t2_str(i8* getelementptr ([34 x i8], [34 x i8]* @si_Chalk_MOP_Class_47, i64 0, i64 0), i64 33)
  call void @t2_hset(%Slot %v38, %Str %v127, %Slot %v126)
  %v129 = load %Slot, %Slot* %v0
  %v130 = call %Slot @f_Chalk_MOP_Class___DEFAULT_13(%Slot %v129)
  %v131 = load i1, i1* @t2_dying
  br i1 %v131, label %unwind24, label %cont25
unwind24:
  %v132 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v132
cont25:
  %v133 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_17, i64 0, i64 0), i64 26)
  call void @t2_hset(%Slot %v38, %Str %v133, %Slot %v130)
  %v135 = call %Array* @t2_new_array()
  %v136 = call %Slot @t2_aref(%Array* %v135)
  %v137 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_48, i64 0, i64 0), i64 28)
  call void @t2_hset(%Slot %v38, %Str %v137, %Slot %v136)
  %v139 = call %Slot @t2_hnew()
  %v140 = call %Str @t2_str(i8* getelementptr ([30 x i8], [30 x i8]* @si_Chalk_MOP_Class_49, i64 0, i64 0), i64 29)
  call void @t2_hset(%Slot %v38, %Str %v140, %Slot %v139)
  %v142 = load %Slot, %Slot* %v0
  %v143 = call %Slot @f_Chalk_MOP_Class___DEFAULT_16(%Slot %v142)
  %v144 = load i1, i1* @t2_dying
  br i1 %v144, label %unwind26, label %cont27
unwind26:
  %v145 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v145
cont27:
  %v146 = call %Str @t2_str(i8* getelementptr ([38 x i8], [38 x i8]* @si_Chalk_MOP_Class_50, i64 0, i64 0), i64 37)
  call void @t2_hset(%Slot %v38, %Str %v146, %Slot %v143)
  %v148 = load %Slot, %Slot* %v0
  %v149 = call %Slot @f_Chalk_MOP_Class___DEFAULT_17(%Slot %v148)
  %v150 = load i1, i1* @t2_dying
  br i1 %v150, label %unwind28, label %cont29
unwind28:
  %v151 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v151
cont29:
  %v152 = call %Str @t2_str(i8* getelementptr ([32 x i8], [32 x i8]* @si_Chalk_MOP_Class_51, i64 0, i64 0), i64 31)
  call void @t2_hset(%Slot %v38, %Str %v152, %Slot %v149)
  %v154 = call %Slot @t2_slot(i8 0, i64 0)
  %v155 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_10, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v38, %Str %v155, %Slot %v154)
  %v157 = load %Slot, %Slot* %v0
  %v158 = call %Slot @f_Chalk_MOP_Class___DEFAULT_19(%Slot %v157)
  %v159 = load i1, i1* @t2_dying
  br i1 %v159, label %unwind30, label %cont31
unwind30:
  %v160 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v160
cont31:
  %v161 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_9, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %v38, %Str %v161, %Slot %v158)
  %v163 = call i64 @t2_hcount(%Slot %v7)
  %v164 = call i1 @t2_truth_i64(i64 %v163)
  br i1 %v164, label %then32, label %else34
then32:
  %v165 = add i64 0, 0
  %v166 = call %Array* @t2_caller(i64 %v165)
  %v167 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v167, %Array* %v166)
  %v169 = add i64 0, 1
  %v170 = call %Slot @t2_aget(%Array* %v167, i64 %v169)
  %v171 = add i64 0, 2
  %v172 = call %Slot @t2_aget(%Array* %v167, i64 %v171)
  %v173 = call %Str @t2_str(i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_MOP_Class_52, i64 0, i64 0), i64 61)
  %v174 = call %Array* @t2_hkeys(%Slot %v7)
  %v175 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_53, i64 0, i64 0), i64 2)
  %v176 = call %Str @t2_join(%Str %v175, %Array* %v174)
  %v177 = call %Str @t2_concat(%Str %v173, %Str %v176)
  %v178 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_MOP_Class_54, i64 0, i64 0), i64 4)
  %v179 = call %Str @t2_concat(%Str %v177, %Str %v178)
  %v180 = call %Str @t2_slot_str(%Slot %v170)
  %v181 = call %Str @t2_concat(%Str %v179, %Str %v180)
  %v182 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_27, i64 0, i64 0), i64 6)
  %v183 = call %Str @t2_concat(%Str %v181, %Str %v182)
  %v184 = call %Str @t2_slot_str(%Slot %v172)
  %v185 = call %Str @t2_concat(%Str %v183, %Str %v184)
  %v186 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_28, i64 0, i64 0), i64 2)
  %v187 = call %Str @t2_concat(%Str %v185, %Str %v186)
  %v188 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_MOP_Class_55, i64 0, i64 0), i64 23)
  %v189 = call %Str @t2_die_msg(%Str %v187, %Str %v188)
  call void @t2_die_unwind(%Str %v189)
  %v191 = call %Slot @t2_slot(i8 0, i64 0)
  ret %Slot %v191
dead33:
  unreachable
else34:
  br label %join35
join35:
  %v192 = load %Slot, %Slot* %v0
  ret %Slot %v192
}

define internal %Slot @f_Chalk_MOP_Class_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @f_Chalk_MOP_Class_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

