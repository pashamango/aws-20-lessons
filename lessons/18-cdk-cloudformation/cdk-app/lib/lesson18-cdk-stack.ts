import * as cdk from 'aws-cdk-lib';
import { Construct } from 'constructs';
import * as s3 from 'aws-cdk-lib/aws-s3';
import * as lambda from 'aws-cdk-lib/aws-lambda';
import * as apigw from 'aws-cdk-lib/aws-apigateway';
import * as dynamodb from 'aws-cdk-lib/aws-dynamodb';

// Lesson 18: the lessons 6-8 stack (Lambda + API Gateway + DynamoDB + S3)
// as code. One stack, one command to create, one command to destroy.
export class Lesson18CdkStack extends cdk.Stack {
  constructor(scope: Construct, id: string, props?: cdk.StackProps) {
    super(scope, id, props);

    const bucket = new s3.Bucket(this, 'Lesson18Bucket', {
      bucketName: `lesson18-stack-bucket-${this.account}`,
      removalPolicy: cdk.RemovalPolicy.DESTROY,
      autoDeleteObjects: true,
      blockPublicAccess: s3.BlockPublicAccess.BLOCK_ALL,
      encryption: s3.BucketEncryption.S3_MANAGED,
    });

    const table = new dynamodb.Table(this, 'Lesson18Leads', {
      tableName: 'lesson18-leads',
      partitionKey: { name: 'lead_id', type: dynamodb.AttributeType.STRING },
      billingMode: dynamodb.BillingMode.PAY_PER_REQUEST,
      removalPolicy: cdk.RemovalPolicy.DESTROY,
    });

    const fn = new lambda.Function(this, 'Lesson18Hello', {
      functionName: 'lesson18-hello',
      runtime: lambda.Runtime.PYTHON_3_12,
      handler: 'index.handler',
      code: lambda.Code.fromAsset('lib/lambda'),
      memorySize: 128,
      timeout: cdk.Duration.seconds(30),
      environment: { TABLE_NAME: table.tableName },
    });
    table.grantReadWriteData(fn);
    bucket.grantReadWrite(fn);

    const api = new apigw.RestApi(this, 'Lesson18Api', {
      restApiName: 'lesson18-api',
      deployOptions: { stageName: 'prod' },
    });
    const hello = api.root.addResource('hello');
    hello.addMethod('GET', new apigw.LambdaIntegration(fn));
    const leads = api.root.addResource('leads');
    leads.addMethod('POST', new apigw.LambdaIntegration(fn));
    const leadById = leads.addResource('{id}');
    leadById.addMethod('GET', new apigw.LambdaIntegration(fn));

    new cdk.CfnOutput(this, 'ApiUrl', { value: api.url });
    new cdk.CfnOutput(this, 'BucketName', { value: bucket.bucketName });
    new cdk.CfnOutput(this, 'TableName', { value: table.tableName });
    new cdk.CfnOutput(this, 'FunctionName', { value: fn.functionName });
  }
}
