library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity spi_master is
    generic (
        G_CLK_DIV : positive  := 50;   -- sys_clk half-periods per SCLK half-period
        G_BITS    : positive  := 8;    -- bits per transaction
        G_CPOL    : std_logic := '0';  -- clock polarity: '0'=idle low, '1'=idle high
        G_CPHA    : std_logic := '0'   -- clock phase:    '0'=sample on leading edge
    );
    port (
        clk     : in  std_logic;
        rst_n   : in  std_logic;
        start   : in  std_logic;
        tx_data : in  std_logic_vector(G_BITS-1 downto 0);
        rx_data : out std_logic_vector(G_BITS-1 downto 0);
        busy    : out std_logic;
        done    : out std_logic;
        o_sclk  : out std_logic;
        o_mosi  : out std_logic;
        i_miso  : in  std_logic;
        o_cs_n  : out std_logic
    );
end entity spi_master;

architecture rtl of spi_master is

    type t_state is (S_IDLE, S_TRANSFER, S_DONE);
    signal state    : t_state := S_IDLE;

    signal clk_cnt  : integer range 0 to G_CLK_DIV-1 := 0;
    signal bit_idx  : integer range 0 to G_BITS-1    := 0;
    signal half_per : std_logic := '0';

    signal sclk_r   : std_logic := G_CPOL;
    signal mosi_r   : std_logic := '0';
    signal cs_n_r   : std_logic := '1';

    signal tx_shift : std_logic_vector(G_BITS-1 downto 0) := (others => '0');
    signal rx_shift : std_logic_vector(G_BITS-1 downto 0) := (others => '0');

    signal tick     : std_logic;

begin

    o_sclk <= sclk_r;
    o_mosi <= mosi_r;
    o_cs_n <= cs_n_r;

    tick <= '1' when clk_cnt = G_CLK_DIV-1 else '0';

    process(clk, rst_n)
    begin
        if rst_n = '0' then
            state    <= S_IDLE;
            clk_cnt  <= 0;
            bit_idx  <= 0;
            half_per <= '0';
            sclk_r   <= G_CPOL;
            mosi_r   <= '0';
            cs_n_r   <= '1';
            busy     <= '0';
            done     <= '0';
            rx_data  <= (others => '0');

        elsif rising_edge(clk) then
            done <= '0';

            if tick = '0' then
                clk_cnt <= clk_cnt + 1;
            else
                clk_cnt <= 0;
            end if;

            case state is

                when S_IDLE =>
                    cs_n_r <= '1';
                    sclk_r <= G_CPOL;
                    busy   <= '0';
                    if start = '1' then
                        tx_shift <= tx_data;
                        bit_idx  <= 0;
                        half_per <= '0';
                        cs_n_r   <= '0';
                        busy     <= '1';
                        clk_cnt  <= 0;
                        if G_CPHA = '0' then
                            mosi_r <= tx_data(G_BITS-1);
                        end if;
                        state <= S_TRANSFER;
                    end if;

                when S_TRANSFER =>
                    if tick = '1' then
                        sclk_r   <= not sclk_r;
                        half_per <= not half_per;

                        if half_per = '0' then
                            -- Leading edge of SCLK
                            if G_CPHA = '0' then
                                rx_shift <= rx_shift(G_BITS-2 downto 0) & i_miso;
                            else
                                mosi_r <= tx_shift(G_BITS-1);
                            end if;
                        else
                            -- Trailing edge of SCLK
                            if G_CPHA = '1' then
                                rx_shift <= rx_shift(G_BITS-2 downto 0) & i_miso;
                            end if;
                            if bit_idx = G_BITS-1 then
                                state <= S_DONE;
                            else
                                bit_idx  <= bit_idx + 1;
                                tx_shift <= tx_shift(G_BITS-2 downto 0) & '0';
                                if G_CPHA = '0' then
                                    mosi_r <= tx_shift(G_BITS-2);
                                end if;
                            end if;
                        end if;
                    end if;

                when S_DONE =>
                    cs_n_r  <= '1';
                    sclk_r  <= G_CPOL;
                    rx_data <= rx_shift;
                    done    <= '1';
                    busy    <= '0';
                    state   <= S_IDLE;

            end case;
        end if;
    end process;

end architecture rtl;
