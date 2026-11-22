module pipeline_control(input wire redirect, load_hazard, execute_wait,
    output wire hold_front, hold_execute, bubble_execute, clear_front);
    assign clear_front=redirect;
    assign hold_front=!redirect && (load_hazard || execute_wait);
    assign hold_execute=!redirect && execute_wait;
    assign bubble_execute=redirect || (!execute_wait && load_hazard);
endmodule
