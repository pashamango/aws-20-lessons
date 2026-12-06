#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { Lesson18CdkStack } from '../lib/lesson18-cdk-stack';

const app = new cdk.App();
// Replace <YOUR_ACCOUNT_ID> with your own AWS account ID before deploy:
// the stack is bound to this account, and the bucket name
// lesson18-stack-bucket-${this.account} is derived from it.
new Lesson18CdkStack(app, 'Lesson18CdkStack', {
  stackName: 'lesson18-stack',
  env: { account: '<YOUR_ACCOUNT_ID>', region: 'us-east-2' },
});
