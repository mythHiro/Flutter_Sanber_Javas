import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/theme/app_colors.dart';
import '../controllers/checkout_controller.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Get.back(),
        ),
        title: const Text('Pengiriman & Checkout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Indikator pemesanan
              _buildProgress(isDark),
              const SizedBox(height: 24),

              // Alamat pengiriman
              _buildSectionTitle('Alamat Pengiriman', isDark),
              const SizedBox(height: 12),

              TextFormField(
                controller: controller.nameController,
                textCapitalization: TextCapitalization.words,
                validator: controller.validateName,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap Penerima',
                  hintText: 'Contoh: Ahmad Rizki',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: controller.phoneController,
                keyboardType: TextInputType.phone,
                validator: controller.validatePhone,
                decoration: const InputDecoration(
                  labelText: 'Nomor WhatsApp / Telepon',
                  hintText: 'Contoh: 081234567890',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: controller.addressController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                validator: controller.validateAddress,
                decoration: const InputDecoration(
                  labelText: 'Alamat Lengkap Rumah',
                  hintText:
                      'Nama jalan, nomor rumah, RT/RW, kelurahan, kecamatan, kota/kabupaten',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),

              // Pilihan kurir
              _buildSectionTitle('Pilih Kurir Pengiriman', isDark),
              const SizedBox(height: 12),

              Obx(
                () => Column(
                  children: [
                    _buildCourierOption(
                      id: 'jne',
                      name: 'JNE',
                      description: 'Reguler',
                      price: 25000,
                      icon: Icons.local_shipping_outlined,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 10),
                    _buildCourierOption(
                      id: 'sicepat',
                      name: 'SiCepat',
                      description: 'Reguler',
                      price: 22000,
                      icon: Icons.delivery_dining_rounded,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 10),
                    _buildCourierOption(
                      id: 'gosend',
                      name: 'GoSend',
                      description: 'Instant Delivery',
                      price: 35000,
                      icon: Icons.moped_outlined,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Metode pembayaran
              _buildSectionTitle('Metode Pembayaran', isDark),
              const SizedBox(height: 12),

              Obx(
                () => Column(
                  children: [
                    _buildPaymentOption(
                      index: 0,
                      title: 'COD (Bayar di Tempat)',
                      subtitle: 'Bayar tunai kepada kurir saat sneakers sampai',
                      icon: Icons.local_shipping_outlined,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 10),
                    _buildPaymentOption(
                      index: 1,
                      title: 'Transfer Bank (BCA / Mandiri)',
                      subtitle: 'Pembayaran melalui transfer bank',
                      icon: Icons.account_balance_outlined,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Kupon diskon
              _buildSectionTitle('Kode Promo', isDark),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => TextField(
                        controller: controller.couponController,
                        textCapitalization: TextCapitalization.characters,
                        enabled: controller.appliedCoupon.value.isEmpty,
                        decoration: const InputDecoration(
                          hintText: 'Masukkan kode promo',
                          prefixIcon: Icon(Icons.confirmation_number_outlined),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Obx(
                    () => SizedBox(
                      width: 90,
                      child: ElevatedButton(
                        onPressed: controller.appliedCoupon.value.isNotEmpty
                            ? controller.removeCoupon
                            : controller.applyCoupon,
                        child: Text(
                          controller.appliedCoupon.value.isNotEmpty
                              ? 'Hapus'
                              : 'Pakai',
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Status kupon
              Obx(
                () => controller.appliedCoupon.value.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.success,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Kupon ${controller.appliedCoupon.value} berhasil digunakan',
                              style: const TextStyle(
                                color: AppColors.success,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 24),

              // Ringkasan pembayaran
              _buildSectionTitle('Ringkasan Pembayaran', isDark),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurfaceCard : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
                ),
                child: Obx(
                  () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPriceRow(
                        'Total Harga Barang (${controller.totalItems} item)',
                        controller.formatRupiah(controller.subtotal),
                        isDark,
                      ),
                      const SizedBox(height: 10),
                      _buildPriceRow(
                        'Pajak (11%)',
                        controller.formatRupiah(controller.tax),
                        isDark,
                      ),
                      const SizedBox(height: 10),
                      _buildPriceRow(
                        'Ongkos Kirim (${controller.courierName})',
                        controller.formatRupiah(controller.shippingCost),
                        isDark,
                      ),
                      const SizedBox(height: 10),
                      _buildPriceRow(
                        'Diskon Promo',
                        '- ${controller.formatRupiah(controller.discount.value)}',
                        isDark,
                        isDiscount: controller.discount.value > 0,
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Tagihan',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              controller.formatRupiah(controller.totalAmount),
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),

      // Tombol checkout
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isDark ? 50 : 20),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Obx(
            () => ElevatedButton.icon(
              icon: controller.isProcessing.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_circle_outline_rounded),
              label: Text(
                controller.isProcessing.value
                    ? 'Memproses Pesanan...'
                    : 'Bayar Sekarang & Buat Pesanan',
              ),
              onPressed: controller.isProcessing.value
                  ? null
                  : controller.placeOrder,
            ),
          ),
        ),
      ),
    );
  }

  // Indikator proses pemesanan
  Widget _buildProgress(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceCard : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStep('1', 'Keranjang', true, isDark),
          _buildStepLine(true),
          _buildStep('2', 'Pengiriman', true, isDark),
          _buildStepLine(false),
          _buildStep('3', 'Selesai', false, isDark),
        ],
      ),
    );
  }

  // Judul section
  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
      ),
    );
  }

  // Step pemesanan
  Widget _buildStep(String number, String label, bool isActive, bool isDark) {
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary
                : (isDark ? AppColors.darkBorder : Colors.grey.shade300),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive
                ? AppColors.primary
                : (isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary),
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(bool isActive) {
    return Container(
      width: 40,
      height: 2,
      color: isActive ? AppColors.primary : Colors.grey.shade300,
      margin: const EdgeInsets.only(bottom: 16),
    );
  }

  // Pilihan kurir
  Widget _buildCourierOption({
    required String id,
    required String name,
    required String description,
    required int price,
    required IconData icon,
    required bool isDark,
  }) {
    final isSelected = controller.selectedCourier.value == id;

    return InkWell(
      onTap: () => controller.selectCourier(id),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceCard : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 28,
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? Colors.white70 : Colors.black54),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              controller.formatRupiah(price),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.primary : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  // Pilihan pembayaran
  Widget _buildPaymentOption({
    required int index,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDark,
  }) {
    final isSelected = controller.selectedPaymentMethod.value == index;

    return InkWell(
      onTap: () => controller.selectPaymentMethod(index),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceCard : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 28,
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? Colors.white70 : Colors.black54),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.primary : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  // Baris ringkasan harga
  Widget _buildPriceRow(
    String label,
    String value,
    bool isDark, {
    bool isDiscount = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isDiscount ? FontWeight.bold : FontWeight.w500,
            color: isDiscount
                ? AppColors.success
                : (isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary),
          ),
        ),
      ],
    );
  }
}
