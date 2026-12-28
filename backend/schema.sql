-- Tables the backend reads and writes. Run once in the Supabase SQL editor.

create table if not exists public.users (
    user_id uuid primary key,
    user_full_name text,
    user_email text unique,
    user_avatar text,
    user_bio text,
    user_story text,
    user_specialties text[] default '{}',
    user_is_chef boolean not null default false,
    user_is_on_fire boolean not null default false,
    user_followers_count integer not null default 0,
    user_following_count integer not null default 0,
    user_recipes_count integer not null default 0,
    user_favourite_recipees text[] default '{}',
    user_devices text
);

create table if not exists public.recipe (
    recipe_id uuid primary key default gen_random_uuid(),
    recipe_owner uuid references public.users (user_id) on delete set null,
    recipe_name text not null,
    recipe_description text,
    recipe_image_url text,
    recipe_servings_count integer,
    recipe_prep_time integer,
    recipe_cook_time integer,
    recipe_calories integer,
    recipe_ingredients text[] default '{}',
    recipe_instructions text[] default '{}',
    recipe_tags text[] default '{}',
    recipe_external_sources jsonb default '[]',
    recipe_is_trending boolean not null default false,
    recipe_is_seasonal boolean not null default false,
    basic_ingredients text,
    title_ar text,
    title_fr text,
    tags_ar text[],
    tags_fr text[],
    steps_ar text[],
    steps_fr text[]
);

create table if not exists public.ingredients (
    ingredient_id uuid primary key default gen_random_uuid(),
    ingredient_name_en text not null,
    ingredient_name_fr text,
    ingredient_name_ar text,
    ingredient_type_en text,
    ingredient_type_fr text,
    ingredient_type_ar text,
    ingredient_image_url text
);

create table if not exists public.follows (
    id uuid primary key default gen_random_uuid(),
    follower_id uuid not null references public.users (user_id) on delete cascade,
    following_id uuid not null references public.users (user_id) on delete cascade,
    unique (follower_id, following_id)
);

create table if not exists public.notifications (
    notification_id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users (user_id) on delete cascade,
    notification_title text,
    notification_type text,
    notification_message text,
    notification_data jsonb default '{}',
    notification_is_read boolean not null default false,
    notification_created_at timestamptz not null default now()
);

-- Row level security with no policies: the public key shipped to clients can read
-- nothing, and only the backend, which holds the secret key, reaches the tables.
alter table public.users enable row level security;
alter table public.recipe enable row level security;
alter table public.ingredients enable row level security;
alter table public.follows enable row level security;
alter table public.notifications enable row level security;
