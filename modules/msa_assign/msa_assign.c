#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/of.h>
#include <linux/of_address.h>
#include <linux/firmware/qcom/qcom_scm.h>

static int __init msa_init(void)
{
	struct device_node *np, *mem;
	struct resource res;
	struct qcom_scm_vmperm perms[2];
	u64 src = BIT(QCOM_SCM_VMID_HLOS);
	int ret;

	np = of_find_node_by_path("/soc@0/wifi@18800000");
	if (!np) {
		pr_err("msa: wifi node not found\n");
		return -ENODEV;
	}

	mem = of_parse_phandle(np, "memory-region", 0);
	if (!mem) {
		of_node_put(np);
		pr_err("msa: no memory-region\n");
		return -ENODEV;
	}

	ret = of_address_to_resource(mem, 0, &res);
	of_node_put(mem);
	of_node_put(np);
	if (ret) {
		pr_err("msa: address_to_resource %d\n", ret);
		return ret;
	}

	perms[0].vmid = QCOM_SCM_VMID_HLOS;
	perms[0].perm = QCOM_SCM_PERM_RW;
	perms[1].vmid = QCOM_SCM_VMID_MSS_MSA;
	perms[1].perm = QCOM_SCM_PERM_RW;

	ret = qcom_scm_assign_mem(res.start, resource_size(&res), &src, perms, 2);
	pr_info("msa: assign 0x%llx size 0x%llx -> HLOS+MSS_MSA ret=%d\n",
		(unsigned long long)res.start,
		(unsigned long long)resource_size(&res), ret);
	return ret;
}

static void __exit msa_exit(void) {}

module_init(msa_init);
module_exit(msa_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Assign WLAN MSA region to MSS_MSA");
