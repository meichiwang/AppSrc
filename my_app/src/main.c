#include <stdio.h>
#include <zephyr/kernel.h>
#include <zephyr/drivers/gpio.h>
#include <zephyr/drivers/sensor.h>
#include <zephyr/devicetree.h>
#ifdef CONFIG_MCP9808
#include <mcp9808.h>
#endif /* CONFIG_MCP9808 */


/* 1000 msec = 1 sec */
#define SLEEP_TIME_MS   1000

/* The devicetree node identifier for the "led0" alias. */
#define LED0_NODE DT_ALIAS(led0)
#ifdef CONFIG_MCP9808
#define MCP9808_NODE DT_NODELABEL(mcp9808)
#endif /* CONFIG_MCP9808 */

/*
 * A build error on this line means your board is unsupported.
 * See the sample documentation for information on how to fix this.
 */
static const struct gpio_dt_spec led = GPIO_DT_SPEC_GET(LED0_NODE, gpios);
#ifdef CONFIG_MCP9808
static const struct device *temp_sensor = DEVICE_DT_GET(MCP9808_NODE);
#endif /* CONFIG_MCP9808 */

int main(void)
{
	int ret_led = 0;
#ifdef CONFIG_MCP9808
	int ret_temperature = 0;
	struct sensor_value temperature;
#endif /* CONFIG_MCP9808 */

	if (!gpio_is_ready_dt(&led)) {
		printf("LED GPIO is not ready\r\n");
	} else {
		ret_led = gpio_pin_configure_dt(&led, GPIO_OUTPUT_ACTIVE);
		if (ret_led < 0) {
			printf("Failed to configure LED GPIO\r\n");
		}
	}

	while (1) {
		if (ret_led == 0) {
			gpio_pin_toggle_dt(&led);
		}

#ifdef CONFIG_MCP9808
		sensor_sample_fetch(temp_sensor);
		ret_temperature = sensor_channel_get(temp_sensor, SENSOR_CHAN_MCP9808, &temperature);
		if (ret_temperature == 0) {
			printf("Temperature: %d.%02d C\r\n", temperature.val1, temperature.val2);
		} else {
			printf("Failed to read temperature: %d\r\n", ret_temperature);
		}
#endif /* CONFIG_MCP9808 */

		k_msleep(SLEEP_TIME_MS);
	}
	return 0;
}
