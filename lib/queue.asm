    ORG 0x8000

    CALL debug_init

    ; Join three jobs to the queue, then take them off in the same order
    LD HL, job_a
    CALL enqueue
    LD HL, job_b
    CALL enqueue
    LD HL, job_c
    CALL enqueue

take_next:
    CALL dequeue         ; HL = the job taken, Z set if there was none
    JR Z, queue_empty
    INC HL
    INC HL               ; skip the two-byte link to reach the job's data
    LD A, (HL)
    CALL print_number
    LD A, ' '
    RST 0x10
    JR take_next

queue_empty:
    LD HL, msg_empty
    CALL print_string
    LD A, 13
    RST 0x10             ; Shows 7 8 9 empty

    RET

; Add the node at HL to the back of the queue.
; A node starts with a two-byte link to the next node (0 = none).
; Changes: A, DE, flags (HL still points at the node)
enqueue:
    XOR A
    LD (HL), A           ; the new node has nothing after it
    INC HL
    LD (HL), A
    DEC HL
    LD DE, (queue_tail)
    LD A, D
    OR E                 ; was the queue empty?
    JR Z, enqueue_first
    EX DE, HL            ; HL = the old last node, DE = the new node
    LD (HL), E           ; old last node's link = new node
    INC HL
    LD (HL), D
    EX DE, HL            ; HL = the new node again
    LD (queue_tail), HL
    RET
enqueue_first:
    LD (queue_head), HL  ; an empty queue: the node is both first and last
    LD (queue_tail), HL
    RET

; Remove the node at the front.
; Output: HL = the node, Z set if the queue was empty.
; Changes: A, DE, HL, flags
dequeue:
    LD HL, (queue_head)
    LD A, H
    OR L                 ; a 16-bit zero test
    RET Z                ; nothing to take
    LD E, (HL)           ; DE = the link to the next node
    INC HL
    LD D, (HL)
    DEC HL               ; HL = the node we are removing
    LD (queue_head), DE  ; the next node becomes the front
    LD A, D
    OR E
    JR NZ, dequeue_done
    LD (queue_tail), DE  ; the queue is now empty: clear the tail as well
dequeue_done:
    OR 1                 ; clear Z, so the caller knows HL is a real node
    RET

queue_head: DW 0
queue_tail: DW 0
msg_empty:  DB "empty", 0

; Each job: two bytes of link, then one byte of data
job_a:  DW 0             ; link (0 for now: enqueue fills it in)
        DB 7             ; data
job_b:  DW 0             ; link (0 for now: enqueue fills it in)
        DB 8             ; data
job_c:  DW 0             ; link (0 for now: enqueue fills it in)
        DB 9             ; data

    INCLUDE "debug_output.asm"
    END 0x8000
