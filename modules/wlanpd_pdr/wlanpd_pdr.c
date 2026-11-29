#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/soc/qcom/pdr.h>

static struct pdr_handle *pdr;
static struct pdr_service *pds;

static void wlanpd_status(int state, char *path, void *priv)
{
	pr_info("wlanpd: state 0x%x path=%s\n", state, path);
}

static int __init wlanpd_init(void)
{
	pdr = pdr_handle_alloc(wlanpd_status, NULL);
	if (IS_ERR(pdr))
		return PTR_ERR(pdr);

	pds = pdr_add_lookup(pdr, "wlan/fw", "msm/modem/wlan_pd");
	if (IS_ERR(pds)) {
		int ret = PTR_ERR(pds);
		pr_err("wlanpd: lookup failed %d\n", ret);
		pdr_handle_release(pdr);
		return ret;
	}

	pr_info("wlanpd: lookup registered\n");
	return 0;
}

static void __exit wlanpd_exit(void)
{
	pdr_handle_release(pdr);
}

module_init(wlanpd_init);
module_exit(wlanpd_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("SM7150 WLAN PD PDR listener");
