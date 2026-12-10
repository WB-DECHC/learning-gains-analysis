import { mount } from 'svelte';
import App from './App.svelte';
import { initAnalytics } from './lib/analytics.js';
import './styles.css';

initAnalytics();
mount(App, { target: document.getElementById('app') });
