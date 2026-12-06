#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { Lesson18CdkStack } from '../lib/lesson18-cdk-stack';

const app = new cdk.App();
new Lesson18CdkStack(app, 'Lesson18CdkStack', {
  stackName: 'lesson18-stack',
  env: { account: '719388800987', region: 'us-east-2' },
});
