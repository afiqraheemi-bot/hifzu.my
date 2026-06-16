<?php

namespace App\Modules\Child\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Child\Infrastructure\Models\Child;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class UpdateChildAvatar
{
    public function __construct(private readonly ChildRepository $children) {}

    public function execute(Child $child, UploadedFile $avatar, string $userId): Child
    {
        if ($child->avatar_url && Storage::disk('public')->exists($this->pathFromUrl($child->avatar_url))) {
            Storage::disk('public')->delete($this->pathFromUrl($child->avatar_url));
        }

        $path = $avatar->store('avatars', 'public');

        return $this->children->update($child, [
            'avatar_url' => Storage::disk('public')->url($path),
            'updated_by' => $userId,
        ]);
    }

    private function pathFromUrl(string $url): string
    {
        return Str::after((string) parse_url($url, PHP_URL_PATH), '/storage/');
    }
}
