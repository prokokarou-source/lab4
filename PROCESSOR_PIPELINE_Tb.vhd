LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY PROCESSOR_PIPELINE_Tb IS
END PROCESSOR_PIPELINE_Tb;

ARCHITECTURE behavior OF PROCESSOR_PIPELINE_Tb IS

    -- Component Declaration for the Unit Under Test
    COMPONENT PROCESSOR_PIPELINE
        PORT(
            Clk   : IN std_logic;
            Reset : IN std_logic
        );
    END COMPONENT;

    -- Inputs
    signal Clk   : std_logic := '0';
    signal Reset : std_logic := '0';

    -- Clock period
    constant Clk_period : time := 10 ns;

BEGIN

    -- Instantiate the Unit Under Test
    uut: PROCESSOR_PIPELINE PORT MAP (
        Clk   => Clk,
        Reset => Reset
    );

    -- Clock process
    Clk_process : process
    begin
        while true loop
            Clk <= '0';
            wait for Clk_period / 2;
            Clk <= '1';
            wait for Clk_period / 2;
        end loop;
    end process;

    -- Stimulus process
    stim_proc: process
    begin

        -- Reset στην αρχή
        Reset <= '1';
        wait for 30 ns;

        Reset <= '0';

        -- Άφησε τον processor να τρέξει αρκετούς κύκλους
        wait for 1000 ns;

        report "Simulation finished" severity note;

        wait;
    end process;

END behavior;