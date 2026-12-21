import http from 'k6/http';
import { sleep } from 'k6';

export const options = {
  stages: [
    { duration: '2m', target: 20 },
    { duration: '6m', target: 100 },
    { duration: '2m', target: 0 },
  ],
};

export default function () {
  http.get(`${__ENV.BASE}/payment`);
  sleep(0.5);
}