<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\User;
use Illuminate\Support\Facades\Hash;

class AdminUserSeeder extends Seeder
{
    /**
     * Run the database seeds.
     *
     * @return void
     */
    public function run()
    {
        // Tự động tìm theo email, nếu có rồi thì cập nhật, chưa có thì tạo mới
        $admin = User::updateOrCreate(
            ['email' => 'admin@admin.com'], // Điều kiện kiểm tra
            [
                'name' => 'Admin',
                'password' => Hash::make('admin'),
                'role' => 'admin',
                'email_verified_at' => now(),
            ]
        );

        // Xuất thông báo ra Terminal chuẩn Laravel
        if ($this->command) {
            $this->command->info("Admin user processed successfully!");
            $this->command->line("Email: admin@admin.com");
            $this->command->line("Password: admin");
        }
    }
}