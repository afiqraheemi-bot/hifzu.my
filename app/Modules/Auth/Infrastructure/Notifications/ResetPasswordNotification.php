<?php

namespace App\Modules\Auth\Infrastructure\Notifications;

use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

class ResetPasswordNotification extends Notification
{
    public function __construct(private readonly string $token) {}

    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    public function toMail(object $notifiable): MailMessage
    {
        return (new MailMessage)
            ->subject('Reset Your HIFZU Password')
            ->line('You requested a password reset for your HIFZU account.')
            ->line('Use the code below in the app to set a new password:')
            ->line($this->token)
            ->line('This code will expire in 60 minutes.')
            ->line('If you did not request a password reset, no further action is required.');
    }
}
