<?php

namespace App\Modules\Hafazan\Presentation\Http\Controllers;

use App\Modules\Hafazan\Application\Actions\ListAyahs;
use App\Modules\Hafazan\Application\Actions\ListSurahs;
use App\Modules\Hafazan\Presentation\Http\Requests\ListAyahsRequest;
use App\Modules\Hafazan\Presentation\Http\Resources\AyahResource;
use App\Modules\Hafazan\Presentation\Http\Resources\SurahResource;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class QuranController
{
    public function surahs(ListSurahs $action): AnonymousResourceCollection
    {
        return SurahResource::collection($action->execute());
    }

    public function ayahs(
        ListAyahsRequest $request,
        string $surah,
        ListAyahs $action,
    ): AnonymousResourceCollection {
        return AyahResource::collection($action->execute(
            $surah,
            $request->integer('from') ?: null,
            $request->integer('to') ?: null,
        ));
    }
}
