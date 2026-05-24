library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity spi_master_tb is
end entity;

architecture sim of spi_master_tb is

    constant C_CLK_DIV : positive := 4;
    constant C_BITS    : positive := 8;

    signal clk     : std_logic := '0';
    signal rst_n   : std_logic := '0';
    signal start   : std_logic := '0';
    signal tx_data : std_logic_vector(C_BITS-1 downto 0) := (others => '0');
    signal rx_data : std_logic_vector(C_BITS-1 downto 0);
    signal busy    : std_logic;
    signal done    : std_logic;
    signal sclk    : std_logic;
    signal mosi    : std_logic;
    signal miso    : std_logic := '0';
    signal cs_n    : std_logic;

    signal miso_shift : std_logic_vector(C_BITS-1 downto 0) := x"A5";

    procedure send_byte(
        signal clk_s    : in  std_logic;
        signal start_s  : out std_logic;
        signal tx_s     : out std_logic_vector(C_BITS-1 downto 0);
        signal done_s   : in  std_logic;
        constant data   : in  std_logic_vector(C_BITS-1 downto 0)
    ) is
    begin
        tx_s   <= data;
        start_s <= '1';
        wait until rising_edge(clk_s);
        start_s <= '0';
        wait until done_s = '1';
        wait until rising_edge(clk_s);
    end procedure;

begin

    clk <= not clk after 5 ns;  -- 100 MHz

    uut : entity work.spi_master
        generic map (
            G_CLK_DIV => C_CLK_DIV,
            G_BITS    => C_BITS,
            G_CPOL    => '0',
            G_CPHA    => '0'
        )
        port map (
            clk     => clk,
            rst_n   => rst_n,
            start   => start,
            tx_data => tx_data,
            rx_data => rx_data,
            busy    => busy,
            done    => done,
            o_sclk  => sclk,
            o_mosi  => mosi,
            i_miso  => miso,
            o_cs_n  => cs_n
        );

    -- Drive MISO with shift register on SCLK falling edge (slave behaviour)
    process(sclk)
    begin
        if falling_edge(sclk) then
            miso       <= miso_shift(C_BITS-1);
            miso_shift <= miso_shift(C_BITS-2 downto 0) & '0';
        end if;
    end process;

    stim : process
    begin
        wait for 20 ns;
        rst_n <= '1';
        wait for 20 ns;

        -- Test 1: transmit 0x55, expect to receive 0xA5
        report "Test 1: TX=0x55, expect RX=0xA5";
        send_byte(clk, start, tx_data, done, x"55");
        assert rx_data = x"A5"
            report "FAIL: expected 0xA5, got " & to_hstring(rx_data)
            severity error;
        report "PASS: RX=" & to_hstring(rx_data);

        wait for 100 ns;

        -- Test 2: back-to-back transfer
        miso_shift <= x"3C";
        report "Test 2: TX=0xFF, expect RX=0x3C";
        send_byte(clk, start, tx_data, done, x"FF");
        assert rx_data = x"3C"
            report "FAIL: expected 0x3C, got " & to_hstring(rx_data)
            severity error;
        report "PASS: RX=" & to_hstring(rx_data);

        wait for 100 ns;
        report "Simulation complete" severity note;
        wait;
    end process;

end architecture sim;
