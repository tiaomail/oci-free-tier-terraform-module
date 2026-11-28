variable "fingerprint" {
  description = "Fingerprint of oci api private key"
  type        = string
}

variable "private_key_path" {
  description = "Path to oci api private key used"
  type        = string
}

variable "region" {
  description = "The oci region where resources will be created"
  type        = string
}

variable "tenancy_ocid" {
  description = "Tenancy ocid where to create the sources"
  type        = string
}

variable "user_ocid" {
  description = "Ocid of user that terraform will use to create the resources"
  type        = string
}

variable "compartment_ocid" {
  description = "Compartment ocid where to create all resources"
  type        = string
}

variable "instance_name" {
  description = "Name of the instance."
  type        = string
}

variable "instance_ad_number" {
  default     = 1
  description = "The availability domain number of the instance. If none is provided, it will start with AD-1 and continue in round-robin."
  type        = number
}

variable "instance_count" {
  default     = 1
  description = "Number of identical instances to launch from a single module."
  type        = number
}

variable "instance_state" {
  default     = "RUNNING"
  description = "(Updatable) The target state for the instance. Could be set to RUNNING or STOPPED."
  type        = string

  validation {
    condition     = contains(["RUNNING", "STOPPED"], var.instance_state)
    error_message = "Accepted values are RUNNING or STOPPED."
  }
}

variable "ssh_public_keys" {
  default     = null
  description = "Public SSH keys to be included in the ~/.ssh/authorized_keys file for the default user on the instance. To provide multiple keys, see docs/instance_ssh_keys.adoc."
  type        = string
}

variable "ssh_private_key" {
  default     = null
  description = "Private SSH key for remote execution."
  type        = string
}

variable "auto_iptables" {
  default     = false
  description = "Automatically configure iptables to allow inbound traffic."
  type        = bool
}

variable "assign_public_ip" {
  default     = false
  description = "Whether the VNIC should be assigned a public IP address."
  type        = bool
}

variable "public_ip" {
  default     = "NONE"
  description = "Whether to create a Public IP to attach to primary vnic and which lifetime. Valid values are NONE, RESERVED or EPHEMERAL."
  type        = string
}

variable "num_instances" {
  default     = 1
  description = "Number of instances to create"
  type        = number
}

variable "availability_domain" {
  default     = 3
  description = "Availability Domain of the instance"
  type        = number
}

variable "instance_shape" {
  default     = "VM.Standard.A1.Flex"
  description = "The shape of an instance."
  type        = string
}

variable "instance_ocpus" {
  default     = 1
  description = "Number of OCPUs"
  type        = number
}

variable "instance_shape_config_memory_in_gbs" {
  default     = 6
  description = "Amount of Memory (GB)"
  type        = number
}

variable "instance_source_type" {
  default     = "image"
  description = "The source type for the instance."
  type        = string
}

variable "boot_volume_size_in_gbs" {
  default     = 200
  description = "Boot volume size in GBs"
  type        = number
}

variable "instance_image_ocid" {
  type = map(string)

  # See https://docs.us-phoenix-1.oraclecloud.com/images/
  # Canonical-Ubuntu-24.04-Minimal-aarch64-2025.01.31-1
  default = {
    "af-johannesburg-1" = "ocid1.image.oc1.af-johannesburg-1.aaaaaaaadc3aikfoiicjid4p76osj2wpdptd4yz7c2vmujqg72iehpw77c7q"
    "ap-chuncheon-1"    = "ocid1.image.oc1.ap-chuncheon-1.aaaaaaaaqfrm6xknqtk57tcwhvucdnomkoqb73dql5vp77h7jctvklq6xdsq"
    "ap-hyderabad-1"    = "ocid1.image.oc1.ap-hyderabad-1.aaaaaaaaiofd52unkspig4aaemzuldfmmmoyjszslnz6nw2im4nugxavpc7q"
    "ap-melbourne-1"    = "ocid1.image.oc1.ap-melbourne-1.aaaaaaaauuadnkt23hhljq7h4cacv7gazfytvi735nldpafzurag3pkbxdna"
    "ap-mumbai-1"       = "ocid1.image.oc1.ap-mumbai-1.aaaaaaaaewupdkvl46hq7ey7z6ve3hpdenis47frrxab3ozhjl6ovko3z4ia"
    "ap-osaka-1"        = "ocid1.image.oc1.ap-osaka-1.aaaaaaaaflfi3ylwcgxksvwae7z3e6dmxj5obsabsqytpo24ltqnamoidxuq"
    "ap-seoul-1"        = "ocid1.image.oc1.ap-seoul-1.aaaaaaaausbvatovxly5qi22o3pchyo47otep3cwsl2q4xdkhanlzugpha2q"
    "ap-singapore-1"    = "ocid1.image.oc1.ap-singapore-1.aaaaaaaasji4wcniajic7mlm7k72ia3dc73vkwiv24glr2x3pbajs5hllblq"
    "ap-sydney-1"       = "ocid1.image.oc1.ap-sydney-1.aaaaaaaad6grmpurb2q24wptqkxb7iqqluemhrf4tkphamaz6dayygb243wq"
    "ap-tokyo-1"        = "ocid1.image.oc1.ap-tokyo-1.aaaaaaaajuc6zkusxi3ynbptr5j2ejyg6eqgfaotyrlqlvjedbcbypueuo4q"
    "ca-montreal-1"     = "ocid1.image.oc1.ca-montreal-1.aaaaaaaakmihp5yik5qqpejbpzchkaygs27l4f2lpo25e4vwdsczvzo6uteq"
    "ca-toronto-1"      = "ocid1.image.oc1.ca-toronto-1.aaaaaaaamzc6zca4cfwvurybyambeleefmnql7ku4iegx2lrprnhbacrww3a"
    "eu-amsterdam-1"    = "ocid1.image.oc1.eu-amsterdam-1.aaaaaaaahc3kbflujx4g536l4yuzzy7udc6ltwlbt7iqbkt33i6zx62yy7va"
    "eu-frankfurt-1"    = "ocid1.image.oc1.eu-frankfurt-1.aaaaaaaatyvlc35jn7kb43qym3lwyd2o7pgttdxt7i7gkuhaezdy2b6vdija"
    "eu-madrid-1"       = "ocid1.image.oc1.eu-madrid-1.aaaaaaaapn2svy4m2x5icvpbb6tg3pcd4ioszvsu3b2lm2nrhwgy7cvwrrnq"
    "eu-marseille-1"    = "ocid1.image.oc1.eu-marseille-1.aaaaaaaakix6z7c3twzasryvj55elaobgwrhqsprrzawkkugtyd77pccr2ia"
    "eu-milan-1"        = "ocid1.image.oc1.eu-milan-1.aaaaaaaajnnnaori7mwfqg72o6tw4j6on4hgoywpclavudfntm24jhxydx6q"
    "eu-paris-1"        = "ocid1.image.oc1.eu-paris-1.aaaaaaaal7gsuv6pdtalp3zjhufyat46kbzmooy7rpxi3nh4js2hcjmezrha"
    "eu-stockholm-1"    = "ocid1.image.oc1.eu-stockholm-1.aaaaaaaa5gfktcgguvxtg4uv5xquigrltcgfcqh4eca4wn7rj24z3z42f3ca"
    "eu-zurich-1"       = "ocid1.image.oc1.eu-zurich-1.aaaaaaaamylv4a6xqghchmh2aohjhnysgr5fxzb2qqj32k4jvlrm7csgkkha"
    "il-jerusalem-1"    = "ocid1.image.oc1.il-jerusalem-1.aaaaaaaanfcbxn6avfh53bx6w4rlpybbnmqdyblyj7ofca6rjkd3f2wpowvq"
    "me-abudhabi-1"     = "ocid1.image.oc1.me-abudhabi-1.aaaaaaaar6tx57lwdiivyowzuglxefgarjttden6h7chzdhbnfjvn2uz76ja"
    "me-dubai-1"        = "ocid1.image.oc1.me-dubai-1.aaaaaaaauj6tvd7wh7f4dspel6yrxml4ibn6rcs5skaba3kzjomq6cecc3da"
    "me-jeddah-1"       = "ocid1.image.oc1.me-jeddah-1.aaaaaaaa4q4nd5l4vlywyt4l3npkspnusah77rsxdfuzv2g7lggxgnbjuhkq"
    "mx-monterrey-1"    = "ocid1.image.oc1.mx-monterrey-1.aaaaaaaasgunfalpex7gumfklhxynzoovcrx4mvxwhvw4pg2y423axapocea"
    "mx-queretaro-1"    = "ocid1.image.oc1.mx-queretaro-1.aaaaaaaanaflrikmti2d2gdcmh2ldf2ttqoagrpkiifselnpthnhz6pbo5ha"
    "sa-bogota-1"       = "ocid1.image.oc1.sa-bogota-1.aaaaaaaai3tuewfgj22aauim5ibyycht3pntezuftagdjtunfovx5djilzda"
    "sa-santiago-1"     = "ocid1.image.oc1.sa-santiago-1.aaaaaaaaj36zjqfz4ljzt27ea5fho2w2zcfvdahpa7kovslusvu6inoxwpsa"
    "sa-saopaulo-1"     = "ocid1.image.oc1.sa-saopaulo-1.aaaaaaaacd2dmt35aapfrbkwxg627dc76s7mr2idqp7lrng3depdv46cgudq"
    "sa-valparaiso-1"   = "ocid1.image.oc1.sa-valparaiso-1.aaaaaaaalixgcasmvfbexc7tofgjqd74a2dbxzysmmwfujr7i2sut5z6yjaq"
    "sa-vinhedo-1"      = "ocid1.image.oc1.sa-vinhedo-1.aaaaaaaay24t7vvbylbauuveqosah4w3kn3z737r7sh5wi7xmkbngfedraca"
    "uk-cardiff-1"      = "ocid1.image.oc1.uk-cardiff-1.aaaaaaaatogkud2s5e73iyer6qckdue2klpaj4iu2bfm7fnbovxnpbu3qviq"
    "uk-london-1"       = "ocid1.image.oc1.uk-london-1.aaaaaaaad3pybi7k2n2uzjprwn5cxwdki2l2e5tfl3vpxkh5uibwedtojebq"
    "us-ashburn-1"      = "ocid1.image.oc1.iad.aaaaaaaaawlhooqpzzix3htnpahbffolayjeywizidlaa2jidklbdpb5rouq"
    "us-chicago-1"      = "ocid1.image.oc1.us-chicago-1.aaaaaaaaakdcf3ut5gysl2ixqqoa6sk2n3muflupzmud6bhzrriro25dvutq"
    "us-phoenix-1"      = "ocid1.image.oc1.phx.aaaaaaaat7pncuml2vq5di45jraszwyrshvoorpuqsrhe5slp7eln4nsqahq"
    "us-sanjose-1"      = "ocid1.image.oc1.us-sanjose-1.aaaaaaaafy4nk2hjdtesoq6cpgfatvxjuq7jbz5dbezoar7hdynf7m2kwfjq"
  }
}
