module http

fn worker_noop() {}

fn test_wait_for_free_worker_does_not_wait_when_pool_is_not_full() {
    mut processes := []thread{}

    processes << spawn worker_noop()

    wait_for_free_worker(mut processes, 2)

    // The pool had room left: the thread must still be tracked, not joined yet.
    assert processes.len == 1
}

fn test_wait_for_free_worker_joins_oldest_thread_and_removes_it_from_pool() {
    mut processes := []thread{}

    processes << spawn worker_noop()
    processes << spawn worker_noop()

    wait_for_free_worker(mut processes, 2)

    // The oldest thread has been joined *and* dequeued: joining it again later
    // (which panics with "unable to join thread") is now impossible.
    assert processes.len == 1
}

fn test_wait_for_free_worker_keeps_pool_bounded_under_load() {
    mut processes := []thread{}
    cpus := u8(4)

    for _ in 0 .. 32 {
        wait_for_free_worker(mut processes, cpus)

        processes << spawn worker_noop()

        assert processes.len <= int(cpus)
    }
}
