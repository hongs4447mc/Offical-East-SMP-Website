const copyrightYear = document.querySelector('#copyright-year');
if (copyrightYear) {
	copyrightYear.textContent = String(new Date().getFullYear());
}

document.querySelectorAll('.copy-ip-button[data-copy-target]').forEach((copyServerIpButton) => {
	const serverAddress = document.querySelector(`#${copyServerIpButton.dataset.copyTarget}`);
	const copyStatus = document.querySelector(`#${copyServerIpButton.dataset.statusTarget}`);

	if (!serverAddress || !copyStatus) {
		return;
	}

	copyServerIpButton.addEventListener('click', async () => {
		const address = serverAddress.textContent?.trim();

		if (!address) {
			copyStatus.textContent = 'Server address is unavailable.';
			return;
		}

		if (!navigator.clipboard?.writeText) {
			copyStatus.textContent = 'Clipboard access is unavailable. Select the address to copy.';
			return;
		}

		try {
			await navigator.clipboard.writeText(address);
			copyStatus.textContent = 'Server address copied.';
		} catch (error) {
			copyStatus.textContent = 'Could not copy automatically. Select the address to copy.';
			console.error('Unable to copy the server address.', error);
		}
	});
});

(() => {
	const episodesSection = document.querySelector('.story-card-episodes');
	const momentsSection = document.querySelector('.story-card-events');
	if (!episodesSection || !momentsSection) {
		return;
	}

	const config = window.EAST_SMP_SUPABASE_CONFIG;
	if (!config?.supabaseUrl || !config?.publishableKey) {
		return;
	}

	const safeUrl = (value) => {
		try {
			const url = new URL(value);
			return ['http:', 'https:'].includes(url.protocol) ? url.href : null;
		} catch {
			return null;
		}
	};

	const fetchRows = async (table, params) => {
		const url = new URL(`/rest/v1/${table}`, config.supabaseUrl);
		url.search = new URLSearchParams(params);
		const response = await fetch(url, {
			headers: {
				apikey: config.publishableKey,
				Authorization: `Bearer ${config.publishableKey}`,
			},
		});
		const rows = await response.json();
		if (!response.ok) {
			throw new Error(rows.message || `Could not load ${table}.`);
		}
		return rows;
	};

	const loadStory = async () => {
		const [settingsRows, episodes, moments] = await Promise.all([
			fetchRows('community_story_settings', {select: '*', limit: '1'}),
			fetchRows('community_story_episodes', {select: '*', published: 'eq.true', order: 'episode_number.asc'}),
			fetchRows('community_story_moments', {select: '*', published: 'eq.true', order: 'moment_at.asc.nullslast'}),
		]);

		const settings = settingsRows[0];
		if (settings) {
			const introTitle = document.querySelector('#story-intro-title');
			const introText = document.querySelector('#story-intro-text');
			const statusTitle = document.querySelector('#story-status-title');
			const statusText = document.querySelector('#story-status-text');
			if (introTitle) introTitle.textContent = settings.intro_title || introTitle.textContent;
			if (introText) introText.textContent = settings.intro_text || introText.textContent;
			if (statusTitle) statusTitle.textContent = settings.status_title || statusTitle.textContent;
			if (statusText) statusText.textContent = settings.status_text || '';
		}

		const oldEmpty = episodesSection.querySelector(':scope > p:not(.section-label)');
		if (oldEmpty) oldEmpty.remove();
		const episodeList = document.createElement('div');
		episodeList.className = 'story-list';
		if (!episodes.length) {
			const empty = document.createElement('p');
			empty.textContent = 'No episodes released yet.';
			episodesSection.append(empty);
		} else {
			episodes.forEach((episode) => {
				const item = document.createElement('article');
				item.className = 'story-item';
				const title = document.createElement('h3');
				title.textContent = `Episode ${episode.episode_number}: ${episode.title}`;
				item.append(title);
				if (episode.description) {
					const description = document.createElement('p');
					description.textContent = episode.description;
					item.append(description);
				}
				const videoUrl = safeUrl(episode.video_url);
				if (videoUrl) {
					const link = document.createElement('a');
					link.className = 'story-item-link';
					link.href = videoUrl;
					link.target = '_blank';
					link.rel = 'noopener noreferrer';
					link.textContent = 'Watch episode ↗';
					item.append(link);
				}
				episodeList.append(item);
			});
			episodesSection.append(episodeList);
		}

		const linkedIds = [...new Set(moments.map((moment) => moment.event_id).filter(Boolean))];
		let linkedEvents = [];
		if (linkedIds.length) {
			linkedEvents = await fetchRows('community_events', {
				select: 'id,title,starts_at',
				id: `in.(${linkedIds.join(',')})`,
				published: 'eq.true',
			});
		}
		const eventById = new Map(linkedEvents.map((event) => [event.id, event]));

		const momentEmpty = momentsSection.querySelector(':scope > p:not(.section-label)');
		if (momentEmpty) momentEmpty.remove();
		const momentList = document.createElement('div');
		momentList.className = 'story-list';
		if (!moments.length) {
			const empty = document.createElement('p');
			empty.textContent = 'Future events and important moments will appear here.';
			momentsSection.append(empty);
	} else {
			moments.forEach((moment) => {
				const item = document.createElement('article');
				item.className = 'story-item';
				const title = document.createElement('h3');
				title.textContent = moment.title;
				item.append(title);
				if (moment.moment_at) {
					const date = new Date(moment.moment_at);
					if (!Number.isNaN(date.getTime())) {
						const time = document.createElement('time');
						time.dateTime = moment.moment_at;
						time.textContent = date.toLocaleString(undefined, {dateStyle: 'medium', timeStyle: 'short'});
						item.append(time);
					}
				}
				if (moment.description) {
					const description = document.createElement('p');
					description.textContent = moment.description;
					item.append(description);
				}
				const linkedEvent = eventById.get(moment.event_id);
				if (linkedEvent) {
					const link = document.createElement('a');
					link.className = 'story-item-link';
					link.href = `event.html?id=${encodeURIComponent(linkedEvent.id)}`;
					link.textContent = `View event: ${linkedEvent.title} →`;
					item.append(link);
				}
				momentList.append(item);
			});
			momentsSection.append(momentList);
		}
	};

	loadStory().catch((error) => console.error('Unable to load the East SMP story.', error));
})();

